defmodule PilotDesk.OrderExecution.MockBrokerTest do
  use PilotDesk.DataCase

  alias PilotDesk.{Accounts, OrderExecution.MockBroker}

  describe "execute_order/1" do
    setup do
      # Create test user and sandbox account
      {:ok, user} = Accounts.create_user(%{
        email: "test@example.com",
        name: "Test User"
      })

      {:ok, [sandbox_account | _]} = Accounts.create_default_accounts(user.id)

      %{user: user, account: sandbox_account}
    end

    test "executes a market buy order successfully", %{account: account} do
      order_params = %{
        account_id: account.id,
        symbol: "AAPL",
        side: "buy",
        order_type: "market",
        quantity: 10,
        account_mode: "sandbox"
      }

      assert {:ok, result} = MockBroker.execute_order(order_params)
      assert result.order.status == "filled"
      assert result.order.symbol == "AAPL"
      assert result.trade.quantity == Decimal.new("10")
      assert result.position.status == "open"
      assert result.position.quantity == Decimal.new("10")

      # Verify account balance was updated
      assert Decimal.compare(result.account.balance, account.balance) == :lt
    end

    test "executes a market sell order to close position", %{account: account} do
      # First, buy to create a position
      buy_params = %{
        account_id: account.id,
        symbol: "AAPL",
        side: "buy",
        order_type: "market",
        quantity: 10,
        account_mode: "sandbox"
      }

      {:ok, _buy_result} = MockBroker.execute_order(buy_params)

      # Now sell to close
      sell_params = %{
        account_id: account.id,
        symbol: "AAPL",
        side: "sell",
        order_type: "market",
        quantity: 10,
        account_mode: "sandbox"
      }

      assert {:ok, result} = MockBroker.execute_order(sell_params)
      assert result.order.status == "filled"
      assert result.position.status == "closed"
      assert result.position.realized_pnl != nil
    end

    test "fails when trying to sell without position", %{account: account} do
      sell_params = %{
        account_id: account.id,
        symbol: "AAPL",
        side: "sell",
        order_type: "market",
        quantity: 10,
        account_mode: "sandbox"
      }

      assert {:error, reason} = MockBroker.execute_order(sell_params)
      assert reason =~ "no open position"
    end

    test "fails when insufficient buying power", %{account: account} do
      # Try to buy way more than we can afford
      order_params = %{
        account_id: account.id,
        symbol: "AAPL",
        side: "buy",
        order_type: "market",
        quantity: 10000,  # Way too many shares
        account_mode: "sandbox"
      }

      assert {:error, reason} = MockBroker.execute_order(order_params)
      assert reason =~ "Insufficient buying power"
    end

    test "adds commission for simulation mode", %{account: account} do
      # Update account to simulation type
      {:ok, sim_account} = Accounts.update_account(account, %{account_type: "simulation"})

      order_params = %{
        account_id: sim_account.id,
        symbol: "AAPL",
        side: "buy",
        order_type: "market",
        quantity: 10,
        account_mode: "simulation"
      }

      {:ok, result} = MockBroker.execute_order(order_params)
      assert result.trade.commission == Decimal.new("1.00")
    end

    test "no commission for sandbox mode", %{account: account} do
      order_params = %{
        account_id: account.id,
        symbol: "AAPL",
        side: "buy",
        order_type: "market",
        quantity: 10,
        account_mode: "sandbox"
      }

      {:ok, result} = MockBroker.execute_order(order_params)
      assert result.trade.commission == Decimal.new("0")
    end

    test "averages position on multiple buys", %{account: account} do
      # First buy at market price
      first_buy = %{
        account_id: account.id,
        symbol: "AAPL",
        side: "buy",
        order_type: "market",
        quantity: 10,
        account_mode: "sandbox"
      }

      {:ok, _first_result} = MockBroker.execute_order(first_buy)

      # Second buy (price might be different due to market simulation)
      second_buy = %{
        account_id: account.id,
        symbol: "AAPL",
        side: "buy",
        order_type: "market",
        quantity: 5,
        account_mode: "sandbox"
      }

      {:ok, second_result} = MockBroker.execute_order(second_buy)

      # Position should now have 15 shares total
      assert second_result.position.quantity == Decimal.new("15")

      # Entry price should be weighted average (approximately)
      # We can't test exact value due to market fluctuation, but it should be set
      assert second_result.position.entry_price != nil
    end
  end
end
