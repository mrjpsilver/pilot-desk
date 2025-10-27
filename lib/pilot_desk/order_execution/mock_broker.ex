defmodule PilotDesk.OrderExecution.MockBroker do
  @moduledoc """
  Mock broker for simulating order execution in sandbox and simulation modes.

  Features:
  - Market and limit order execution
  - Fill latency simulation
  - Position management (open/close/update)
  - Account balance updates
  - Trade record creation
  - Mode-specific behavior (instant for sandbox, realistic for simulation)
  """

  alias PilotDesk.{Accounts, Trading}
  alias PilotDesk.MarketData.Server, as: MarketData

  @type order_params :: %{
    account_id: integer(),
    symbol: String.t(),
    side: String.t(),  # "buy" or "sell"
    order_type: String.t(),  # "market" or "limit"
    quantity: Decimal.t() | number(),
    limit_price: Decimal.t() | number() | nil,
    account_mode: String.t()  # "sandbox", "simulation", or "live"
  }

  @type execution_result :: {:ok, %{
    order: Trading.Order.t(),
    trade: Trading.Trade.t() | nil,
    position: Trading.Position.t() | nil,
    account: Accounts.Account.t()
  }} | {:error, String.t()}

  @doc """
  Executes an order through the mock broker.

  ## Parameters
    - order_params: Map containing order details

  ## Returns
    - {:ok, result_map} with order, trade, position, and updated account
    - {:error, reason} if execution fails

  ## Examples

      iex> execute_order(%{
      ...>   account_id: 1,
      ...>   symbol: "AAPL",
      ...>   side: "buy",
      ...>   order_type: "market",
      ...>   quantity: 10,
      ...>   account_mode: "sandbox"
      ...> })
      {:ok, %{order: %Order{}, trade: %Trade{}, position: %Position{}, account: %Account{}}}
  """
  @spec execute_order(order_params()) :: execution_result()
  def execute_order(params) do
    with {:ok, account} <- validate_account(params.account_id),
         {:ok, market_price} <- get_current_price(params.symbol),
         {:ok, fill_price} <- determine_fill_price(params, market_price),
         {:ok, order} <- create_order(params),
         :ok <- validate_buying_power(account, params, fill_price),
         {:ok, filled_order, trade} <- fill_order(order, fill_price, params),
         {:ok, position} <- update_or_create_position(filled_order, trade, account.id),
         {:ok, updated_account} <- update_account_balance(account, trade) do

      # Simulate latency for simulation mode
      if params.account_mode == "simulation" do
        Process.sleep(:rand.uniform(1000) + 500)  # 500-1500ms delay
      end

      {:ok, %{
        order: filled_order,
        trade: trade,
        position: position,
        account: updated_account
      }}
    else
      {:error, reason} -> {:error, reason}
    end
  end

  # Validates that the account exists and is accessible.
  defp validate_account(account_id) do
    case Accounts.get_account!(account_id) do
      nil -> {:error, "Account not found"}
      account -> {:ok, account}
    end
  rescue
    Ecto.NoResultsError -> {:error, "Account not found"}
  end

  # Gets the current market price for a symbol.
  defp get_current_price(symbol) do
    case MarketData.get_price(symbol) do
      nil -> {:error, "Symbol #{symbol} not found or market data unavailable"}
      price -> {:ok, Decimal.new(to_string(price))}
    end
  end

  # Determines the fill price based on order type and current market price.
  # For market orders: fills at current market price with small slippage in simulation mode
  # For limit orders: checks if limit price condition is met
  defp determine_fill_price(%{order_type: "market", side: side, account_mode: mode}, market_price) do
    # Add slippage for simulation mode
    slippage = if mode == "simulation" do
      slippage_pct = (:rand.uniform(20) - 10) / 100.0  # -0.1% to +0.1%
      direction = if side == "buy", do: 1, else: -1
      Decimal.mult(market_price, Decimal.new(to_string(1 + (slippage_pct * direction / 100))))
    else
      market_price
    end

    {:ok, slippage}
  end

  defp determine_fill_price(%{order_type: "limit", side: side, limit_price: limit_price}, market_price) do
    limit_decimal = Decimal.new(to_string(limit_price))

    can_fill = case side do
      "buy" -> Decimal.compare(market_price, limit_decimal) in [:lt, :eq]
      "sell" -> Decimal.compare(market_price, limit_decimal) in [:gt, :eq]
    end

    if can_fill do
      {:ok, limit_decimal}
    else
      {:error, "Limit order cannot be filled at current market price"}
    end
  end

  defp determine_fill_price(_params, _market_price) do
    {:error, "Invalid order type"}
  end

  # Creates an order record in pending status.
  defp create_order(params) do
    order_attrs = %{
      account_id: params.account_id,
      symbol: params.symbol,
      side: params.side,
      order_type: params.order_type,
      quantity: Decimal.new(to_string(params.quantity)),
      limit_price: if(params[:limit_price], do: Decimal.new(to_string(params.limit_price)), else: nil),
      status: "pending",
      submitted_at: DateTime.utc_now()
    }

    Trading.create_order(order_attrs)
  end

  # Validates that the account has sufficient buying power for the trade.
  defp validate_buying_power(account, %{side: "buy", quantity: quantity}, fill_price) do
    cost = Decimal.mult(Decimal.new(to_string(quantity)), fill_price)

    if Decimal.compare(account.buying_power, cost) in [:gt, :eq] do
      :ok
    else
      {:error, "Insufficient buying power. Required: $#{cost}, Available: $#{account.buying_power}"}
    end
  end

  defp validate_buying_power(_account, %{side: "sell"}, _fill_price) do
    # For sells, we should validate position exists with sufficient quantity
    # For now, we'll allow it (will be enhanced in position validation)
    :ok
  end

  # Fills the order and creates a trade record.
  defp fill_order(order, fill_price, params) do
    filled_quantity = params.quantity
    commission = calculate_commission(fill_price, filled_quantity, params.account_mode)

    # Update order to filled status
    case Trading.fill_order(order, Decimal.new(to_string(filled_quantity)), fill_price) do
      {:ok, filled_order} ->
        # Create trade record
        trade_attrs = %{
          order_id: filled_order.id,
          symbol: params.symbol,
          side: params.side,
          quantity: Decimal.new(to_string(filled_quantity)),
          price: fill_price,
          executed_at: DateTime.utc_now(),
          commission: commission
        }

        case Trading.create_trade(trade_attrs) do
          {:ok, trade} -> {:ok, filled_order, trade}
          {:error, changeset} -> {:error, "Failed to create trade: #{inspect(changeset)}"}
        end

      {:error, changeset} -> {:error, "Failed to fill order: #{inspect(changeset)}"}
    end
  end

  # Calculates commission for the trade.
  # Sandbox: $0, Simulation: $1 per trade, Live: (will use real broker fees)
  defp calculate_commission(_fill_price, _quantity, "sandbox"), do: Decimal.new("0")
  defp calculate_commission(_fill_price, _quantity, "simulation"), do: Decimal.new("1.00")
  defp calculate_commission(_fill_price, _quantity, _mode), do: Decimal.new("0")

  # Creates a new position or updates an existing one based on the trade.
  defp update_or_create_position(order, trade, account_id) do
    existing_position = Trading.get_open_position_by_symbol(account_id, order.symbol)

    case {existing_position, order.side} do
      {nil, "buy"} ->
        # Create new long position
        create_position(order, trade, account_id)

      {%{} = position, "buy"} ->
        # Add to existing position (average up)
        add_to_position(position, trade)

      {%{} = position, "sell"} ->
        # Close or reduce position
        close_or_reduce_position(position, trade)

      {nil, "sell"} ->
        # Error: trying to sell without a position (short selling not yet supported)
        {:error, "Cannot sell #{order.symbol} - no open position found"}
    end
  end

  defp create_position(order, trade, account_id) do
    position_attrs = %{
      account_id: account_id,
      symbol: order.symbol,
      quantity: trade.quantity,
      entry_price: trade.price,
      current_price: trade.price,
      entry_time: trade.executed_at,
      status: "open",
      unrealized_pnl: Decimal.new("0"),
      realized_pnl: Decimal.new("0")
    }

    Trading.create_position(position_attrs)
  end

  defp add_to_position(position, trade) do
    # Calculate new average entry price
    current_value = Decimal.mult(position.entry_price, position.quantity)
    trade_value = Decimal.mult(trade.price, trade.quantity)
    total_value = Decimal.add(current_value, trade_value)

    new_quantity = Decimal.add(position.quantity, trade.quantity)
    new_entry_price = Decimal.div(total_value, new_quantity)

    # Calculate unrealized P&L
    unrealized_pnl = Decimal.mult(
      Decimal.sub(trade.price, new_entry_price),
      new_quantity
    )

    Trading.update_position(position, %{
      quantity: new_quantity,
      entry_price: new_entry_price,
      current_price: trade.price,
      unrealized_pnl: unrealized_pnl
    })
  end

  defp close_or_reduce_position(position, trade) do
    position_quantity = position.quantity
    trade_quantity = trade.quantity

    cond do
      # Closing entire position
      Decimal.equal?(position_quantity, trade_quantity) ->
        Trading.close_position(position, trade.price)

      # Reducing position
      Decimal.compare(trade_quantity, position_quantity) == :lt ->
        new_quantity = Decimal.sub(position_quantity, trade_quantity)

        # Calculate realized P&L for the closed portion
        realized_pnl = Decimal.mult(
          Decimal.sub(trade.price, position.entry_price),
          trade_quantity
        )

        # Calculate unrealized P&L for remaining position
        unrealized_pnl = Decimal.mult(
          Decimal.sub(trade.price, position.entry_price),
          new_quantity
        )

        Trading.update_position(position, %{
          quantity: new_quantity,
          current_price: trade.price,
          unrealized_pnl: unrealized_pnl,
          realized_pnl: Decimal.add(position.realized_pnl || Decimal.new("0"), realized_pnl)
        })

      # Error: trying to sell more than owned
      true ->
        {:error, "Cannot sell #{trade_quantity} shares - only #{position_quantity} shares owned"}
    end
  end

  # Updates account balance and buying power after trade execution.
  defp update_account_balance(account, trade) do
    trade_value = Decimal.mult(trade.price, trade.quantity)
    total_cost = Decimal.add(trade_value, trade.commission)

    {new_balance, new_buying_power} = case trade.side do
      "buy" ->
        # Deduct cost from balance and buying power
        {
          Decimal.sub(account.balance, total_cost),
          Decimal.sub(account.buying_power, total_cost)
        }

      "sell" ->
        # Add proceeds to balance and buying power (minus commission)
        proceeds = Decimal.sub(trade_value, trade.commission)
        {
          Decimal.add(account.balance, proceeds),
          Decimal.add(account.buying_power, proceeds)
        }
    end

    Accounts.update_account_financials(account, %{
      balance: new_balance,
      buying_power: new_buying_power
    })
  end
end
