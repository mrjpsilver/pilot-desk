defmodule PilotDesk.Trading do
  @moduledoc """
  The Trading context handles positions, orders, and trade execution.

  This includes:
  - Position tracking (open and closed)
  - Order management (creation, execution, cancellation)
  - Trade history and execution records
  - P&L calculations
  """

  import Ecto.Query, warn: false
  alias PilotDesk.Repo
  alias PilotDesk.Trading.{Position, Order, Trade}

  ## Position functions

  @doc """
  Returns the list of positions.

  ## Examples

      iex> list_positions()
      [%Position{}, ...]

  """
  def list_positions do
    Repo.all(Position)
  end

  @doc """
  Returns the list of positions for a specific account.

  ## Examples

      iex> list_account_positions(account_id)
      [%Position{}, ...]

  """
  def list_account_positions(account_id) do
    Position
    |> where([p], p.account_id == ^account_id)
    |> order_by([p], desc: p.entry_time)
    |> Repo.all()
  end

  @doc """
  Returns the list of open positions for a specific account.

  ## Examples

      iex> list_open_positions(account_id)
      [%Position{}, ...]

  """
  def list_open_positions(account_id) do
    Position
    |> where([p], p.account_id == ^account_id and p.status == "open")
    |> order_by([p], desc: p.entry_time)
    |> Repo.all()
  end

  @doc """
  Returns the list of closed positions for a specific account.

  ## Examples

      iex> list_closed_positions(account_id)
      [%Position{}, ...]

  """
  def list_closed_positions(account_id) do
    Position
    |> where([p], p.account_id == ^account_id and p.status == "closed")
    |> order_by([p], desc: p.exit_time)
    |> Repo.all()
  end

  @doc """
  Gets a single position.

  Raises `Ecto.NoResultsError` if the Position does not exist.

  ## Examples

      iex> get_position!(123)
      %Position{}

      iex> get_position!(456)
      ** (Ecto.NoResultsError)

  """
  def get_position!(id), do: Repo.get!(Position, id)

  @doc """
  Gets an open position by account_id and symbol.

  Returns `nil` if no open position exists.

  ## Examples

      iex> get_open_position_by_symbol(account_id, "AAPL")
      %Position{}

  """
  def get_open_position_by_symbol(account_id, symbol) do
    Position
    |> where([p], p.account_id == ^account_id and p.symbol == ^symbol and p.status == "open")
    |> Repo.one()
  end

  @doc """
  Creates a position.

  ## Examples

      iex> create_position(%{field: value})
      {:ok, %Position{}}

      iex> create_position(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_position(attrs \\ %{}) do
    %Position{}
    |> Position.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a position.

  ## Examples

      iex> update_position(position, %{field: new_value})
      {:ok, %Position{}}

      iex> update_position(position, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_position(%Position{} = position, attrs) do
    position
    |> Position.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a position.

  ## Examples

      iex> delete_position(position)
      {:ok, %Position{}}

      iex> delete_position(position)
      {:error, %Ecto.Changeset{}}

  """
  def delete_position(%Position{} = position) do
    Repo.delete(position)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking position changes.

  ## Examples

      iex> change_position(position)
      %Ecto.Changeset{data: %Position{}}

  """
  def change_position(%Position{} = position, attrs \\ %{}) do
    Position.changeset(position, attrs)
  end

  @doc """
  Updates the current price and unrealized P&L for a position.

  ## Examples

      iex> update_position_price(position, Decimal.new("150.00"))
      {:ok, %Position{}}

  """
  def update_position_price(%Position{} = position, current_price) do
    quantity = position.quantity
    entry_price = position.entry_price

    unrealized_pnl = Decimal.mult(
      Decimal.sub(current_price, entry_price),
      quantity
    )

    update_position(position, %{
      current_price: current_price,
      unrealized_pnl: unrealized_pnl
    })
  end

  @doc """
  Closes a position.

  ## Examples

      iex> close_position(position, exit_price)
      {:ok, %Position{}}

  """
  def close_position(%Position{} = position, exit_price) do
    exit_time = DateTime.utc_now()
    quantity = position.quantity
    entry_price = position.entry_price

    realized_pnl = Decimal.mult(
      Decimal.sub(exit_price, entry_price),
      quantity
    )

    update_position(position, %{
      status: "closed",
      exit_price: exit_price,
      exit_time: exit_time,
      realized_pnl: realized_pnl,
      unrealized_pnl: Decimal.new("0")
    })
  end

  ## Order functions

  @doc """
  Returns the list of orders.

  ## Examples

      iex> list_orders()
      [%Order{}, ...]

  """
  def list_orders do
    Repo.all(Order)
  end

  @doc """
  Returns the list of orders for a specific account.

  ## Examples

      iex> list_account_orders(account_id)
      [%Order{}, ...]

  """
  def list_account_orders(account_id) do
    Order
    |> where([o], o.account_id == ^account_id)
    |> order_by([o], desc: o.submitted_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of pending orders for a specific account.

  ## Examples

      iex> list_pending_orders(account_id)
      [%Order{}, ...]

  """
  def list_pending_orders(account_id) do
    Order
    |> where([o], o.account_id == ^account_id and o.status == "pending")
    |> order_by([o], desc: o.submitted_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of filled orders for a specific account.

  ## Examples

      iex> list_filled_orders(account_id)
      [%Order{}, ...]

  """
  def list_filled_orders(account_id) do
    Order
    |> where([o], o.account_id == ^account_id and o.status == "filled")
    |> order_by([o], desc: o.filled_at)
    |> Repo.all()
  end

  @doc """
  Gets a single order.

  Raises `Ecto.NoResultsError` if the Order does not exist.

  ## Examples

      iex> get_order!(123)
      %Order{}

      iex> get_order!(456)
      ** (Ecto.NoResultsError)

  """
  def get_order!(id), do: Repo.get!(Order, id)

  @doc """
  Creates an order.

  ## Examples

      iex> create_order(%{field: value})
      {:ok, %Order{}}

      iex> create_order(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_order(attrs \\ %{}) do
    attrs_with_defaults = Map.merge(
      %{
        status: "pending",
        submitted_at: DateTime.utc_now()
      },
      attrs
    )

    %Order{}
    |> Order.changeset(attrs_with_defaults)
    |> Repo.insert()
  end

  @doc """
  Updates an order.

  ## Examples

      iex> update_order(order, %{field: new_value})
      {:ok, %Order{}}

      iex> update_order(order, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_order(%Order{} = order, attrs) do
    order
    |> Order.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an order.

  ## Examples

      iex> delete_order(order)
      {:ok, %Order{}}

      iex> delete_order(order)
      {:error, %Ecto.Changeset{}}

  """
  def delete_order(%Order{} = order) do
    Repo.delete(order)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking order changes.

  ## Examples

      iex> change_order(order)
      %Ecto.Changeset{data: %Order{}}

  """
  def change_order(%Order{} = order, attrs \\ %{}) do
    Order.changeset(order, attrs)
  end

  @doc """
  Cancels an order.

  ## Examples

      iex> cancel_order(order)
      {:ok, %Order{}}

  """
  def cancel_order(%Order{} = order) do
    update_order(order, %{
      status: "cancelled",
      cancelled_at: DateTime.utc_now()
    })
  end

  @doc """
  Fills an order (marks it as filled with execution details).

  ## Examples

      iex> fill_order(order, filled_quantity, filled_avg_price)
      {:ok, %Order{}}

  """
  def fill_order(%Order{} = order, filled_quantity, filled_avg_price) do
    update_order(order, %{
      status: "filled",
      filled_at: DateTime.utc_now(),
      filled_quantity: filled_quantity,
      filled_avg_price: filled_avg_price
    })
  end

  ## Trade functions

  @doc """
  Returns the list of trades.

  ## Examples

      iex> list_trades()
      [%Trade{}, ...]

  """
  def list_trades do
    Repo.all(Trade)
  end

  @doc """
  Returns the list of trades for a specific order.

  ## Examples

      iex> list_order_trades(order_id)
      [%Trade{}, ...]

  """
  def list_order_trades(order_id) do
    Trade
    |> where([t], t.order_id == ^order_id)
    |> order_by([t], desc: t.executed_at)
    |> Repo.all()
  end

  @doc """
  Gets a single trade.

  Raises `Ecto.NoResultsError` if the Trade does not exist.

  ## Examples

      iex> get_trade!(123)
      %Trade{}

      iex> get_trade!(456)
      ** (Ecto.NoResultsError)

  """
  def get_trade!(id), do: Repo.get!(Trade, id)

  @doc """
  Creates a trade.

  ## Examples

      iex> create_trade(%{field: value})
      {:ok, %Trade{}}

      iex> create_trade(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_trade(attrs \\ %{}) do
    attrs_with_defaults = Map.merge(
      %{
        executed_at: DateTime.utc_now(),
        commission: Decimal.new("0")
      },
      attrs
    )

    %Trade{}
    |> Trade.changeset(attrs_with_defaults)
    |> Repo.insert()
  end

  @doc """
  Updates a trade.

  ## Examples

      iex> update_trade(trade, %{field: new_value})
      {:ok, %Trade{}}

      iex> update_trade(trade, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_trade(%Trade{} = trade, attrs) do
    trade
    |> Trade.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a trade.

  ## Examples

      iex> delete_trade(trade)
      {:ok, %Trade{}}

      iex> delete_trade(trade)
      {:error, %Ecto.Changeset{}}

  """
  def delete_trade(%Trade{} = trade) do
    Repo.delete(trade)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking trade changes.

  ## Examples

      iex> change_trade(trade)
      %Ecto.Changeset{data: %Trade{}}

  """
  def change_trade(%Trade{} = trade, attrs \\ %{}) do
    Trade.changeset(trade, attrs)
  end

  ## Business logic functions

  @doc """
  Calculates total P&L for an account (realized + unrealized).

  ## Examples

      iex> calculate_total_pnl(account_id)
      Decimal.new("1234.56")

  """
  def calculate_total_pnl(account_id) do
    positions = list_account_positions(account_id)

    Enum.reduce(positions, Decimal.new("0"), fn position, acc ->
      pnl = if position.status == "open" do
        position.unrealized_pnl || Decimal.new("0")
      else
        position.realized_pnl || Decimal.new("0")
      end

      Decimal.add(acc, pnl)
    end)
  end

  @doc """
  Calculates total realized P&L for an account.

  ## Examples

      iex> calculate_realized_pnl(account_id)
      Decimal.new("1234.56")

  """
  def calculate_realized_pnl(account_id) do
    closed_positions = list_closed_positions(account_id)

    Enum.reduce(closed_positions, Decimal.new("0"), fn position, acc ->
      pnl = position.realized_pnl || Decimal.new("0")
      Decimal.add(acc, pnl)
    end)
  end

  @doc """
  Calculates total unrealized P&L for an account.

  ## Examples

      iex> calculate_unrealized_pnl(account_id)
      Decimal.new("1234.56")

  """
  def calculate_unrealized_pnl(account_id) do
    open_positions = list_open_positions(account_id)

    Enum.reduce(open_positions, Decimal.new("0"), fn position, acc ->
      pnl = position.unrealized_pnl || Decimal.new("0")
      Decimal.add(acc, pnl)
    end)
  end

  @doc """
  Counts the number of open positions for an account.

  ## Examples

      iex> count_open_positions(account_id)
      5

  """
  def count_open_positions(account_id) do
    Position
    |> where([p], p.account_id == ^account_id and p.status == "open")
    |> Repo.aggregate(:count)
  end
end
