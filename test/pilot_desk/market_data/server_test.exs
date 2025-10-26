defmodule PilotDesk.MarketData.ServerTest do
  use ExUnit.Case, async: false

  alias PilotDesk.MarketData.Server

  setup do
    # Server is already started by the application supervision tree
    :ok
  end

  describe "get_price/1" do
    test "returns current price for a symbol" do
      price = Server.get_price("AAPL")
      assert is_float(price)
      assert price > 0
    end

    test "returns nil for unknown symbol" do
      price = Server.get_price("UNKNOWN")
      assert is_nil(price)
    end
  end

  describe "get_all_prices/0" do
    test "returns map of all symbol prices" do
      prices = Server.get_all_prices()

      assert is_map(prices)
      assert Map.has_key?(prices, "AAPL")
      assert Map.has_key?(prices, "MSFT")
      assert Map.has_key?(prices, "GOOGL")
      assert Map.has_key?(prices, "TSLA")
      assert Map.has_key?(prices, "NVDA")
      assert Map.has_key?(prices, "SPY")
    end

    test "each symbol has required fields" do
      prices = Server.get_all_prices()
      aapl = Map.get(prices, "AAPL")

      assert Map.has_key?(aapl, :name)
      assert Map.has_key?(aapl, :price)
      assert Map.has_key?(aapl, :open)
      assert Map.has_key?(aapl, :high)
      assert Map.has_key?(aapl, :low)
      assert Map.has_key?(aapl, :volume)
      assert Map.has_key?(aapl, :change)
      assert Map.has_key?(aapl, :change_percent)
    end
  end

  describe "get_ohlcv/3" do
    test "returns OHLCV data for a symbol" do
      candles = Server.get_ohlcv("AAPL", "15m", 10)

      assert is_list(candles)
      assert length(candles) == 10
    end

    test "each candle has required fields" do
      candles = Server.get_ohlcv("AAPL", "15m", 5)
      candle = List.first(candles)

      assert Map.has_key?(candle, :time)
      assert Map.has_key?(candle, :open)
      assert Map.has_key?(candle, :high)
      assert Map.has_key?(candle, :low)
      assert Map.has_key?(candle, :close)
      assert Map.has_key?(candle, :volume)
    end

    test "high is greater than or equal to open and close" do
      candles = Server.get_ohlcv("AAPL", "15m", 10)

      Enum.each(candles, fn candle ->
        assert candle.high >= candle.open
        assert candle.high >= candle.close
      end)
    end

    test "low is less than or equal to open and close" do
      candles = Server.get_ohlcv("AAPL", "15m", 10)

      Enum.each(candles, fn candle ->
        assert candle.low <= candle.open
        assert candle.low <= candle.close
      end)
    end

    test "supports different timeframes" do
      timeframes = ["1m", "5m", "15m", "1h", "4h", "1d"]

      Enum.each(timeframes, fn timeframe ->
        candles = Server.get_ohlcv("AAPL", timeframe, 5)
        assert length(candles) == 5
      end)
    end

    test "returns empty list for unknown symbol" do
      candles = Server.get_ohlcv("UNKNOWN", "15m", 10)
      assert candles == []
    end
  end

  describe "PubSub subscriptions" do
    test "subscribe/1 allows receiving updates for specific symbol" do
      Server.subscribe("AAPL")

      # Wait for at least one update (server updates every 1 second)
      assert_receive {:price_update, "AAPL", data}, 2000

      assert is_map(data)
      assert Map.has_key?(data, :price)
    end

    test "subscribe_all/0 allows receiving all market updates" do
      Server.subscribe_all()

      # Wait for market update
      assert_receive {:market_update, data}, 2000

      assert is_map(data)
      assert Map.has_key?(data, "AAPL")
      assert Map.has_key?(data, "MSFT")
    end
  end

  describe "price updates" do
    test "prices change over time" do
      initial_price = Server.get_price("AAPL")

      # Wait for a few updates
      Process.sleep(3000)

      updated_price = Server.get_price("AAPL")

      # Price should have changed (very unlikely to be exactly the same after 3 seconds)
      assert initial_price != updated_price
    end

    test "volume increases over time" do
      initial_data = Server.get_all_prices() |> Map.get("AAPL")
      initial_volume = initial_data.volume

      # Wait for updates
      Process.sleep(2000)

      updated_data = Server.get_all_prices() |> Map.get("AAPL")
      updated_volume = updated_data.volume

      # Volume should increase
      assert updated_volume > initial_volume
    end
  end

  describe "market hours" do
    test "market_status/0 returns status information" do
      status = Server.market_status()

      assert is_map(status)
      assert Map.has_key?(status, :open)
      assert Map.has_key?(status, :simulate_hours)
      assert is_boolean(status.open)
      assert is_boolean(status.simulate_hours)
    end

    test "market_open?/0 returns boolean" do
      is_open = Server.market_open?()
      assert is_boolean(is_open)

      # By default, the server runs with simulate_hours: false, so it should always be open
      assert is_open == true
    end

    test "market status includes next open/close times when appropriate" do
      status = Server.market_status()

      # Since we're running without simulated hours by default, both should be nil or have values
      # We just verify the structure exists
      assert Map.has_key?(status, :next_open)
      assert Map.has_key?(status, :next_close)
    end
  end
end
