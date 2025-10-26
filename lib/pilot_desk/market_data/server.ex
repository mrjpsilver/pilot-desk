defmodule PilotDesk.MarketData.Server do
  @moduledoc """
  GenServer that simulates real-time market data updates.
  Broadcasts price updates via PubSub to all subscribed processes.
  """
  use GenServer

  require Logger

  # Update every 1 second
  @update_interval 1000
  @pubsub PilotDesk.PubSub

  # Market hours configuration (Eastern Time)
  @market_open_hour 9
  @market_open_minute 30
  @market_close_hour 16
  @market_close_minute 0

  # Client API

  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  @doc """
  Subscribe to market data updates for a specific symbol.
  """
  def subscribe(symbol) do
    Phoenix.PubSub.subscribe(@pubsub, "market_data:#{symbol}")
  end

  @doc """
  Subscribe to all market data updates.
  """
  def subscribe_all do
    Phoenix.PubSub.subscribe(@pubsub, "market_data:all")
  end

  @doc """
  Get current price for a symbol.
  """
  def get_price(symbol) do
    GenServer.call(__MODULE__, {:get_price, symbol})
  end

  @doc """
  Get all current prices.
  """
  def get_all_prices do
    GenServer.call(__MODULE__, :get_all_prices)
  end

  @doc """
  Get OHLCV data for a symbol (last N candles).
  """
  def get_ohlcv(symbol, timeframe, count \\ 100) do
    GenServer.call(__MODULE__, {:get_ohlcv, symbol, timeframe, count})
  end

  @doc """
  Get current market status (open/closed).
  """
  def market_status do
    GenServer.call(__MODULE__, :market_status)
  end

  @doc """
  Check if the market is currently open.
  """
  def market_open? do
    GenServer.call(__MODULE__, :market_open?)
  end

  # Server Callbacks

  @impl true
  def init(opts) do
    # Initialize market data for common symbols
    symbols = initialize_symbols()

    # Determine if we should simulate market hours or always be open (for demos/testing)
    # Default to always open for development ease
    simulate_hours = Keyword.get(opts, :simulate_hours, false)

    # Schedule the first update
    schedule_update()

    market_open = market_open_now?()

    status_msg =
      if simulate_hours,
        do: if(market_open, do: "open", else: "closed"),
        else: "always open (simulation)"

    Logger.info(
      "MarketData.Server started with #{map_size(symbols)} symbols - market: #{status_msg}"
    )

    {:ok,
     %{
       symbols: symbols,
       candles: %{},
       simulate_hours: simulate_hours,
       market_open: market_open
     }}
  end

  @impl true
  def handle_call({:get_price, symbol}, _from, state) do
    price = get_in(state.symbols, [symbol, :price])
    {:reply, price, state}
  end

  @impl true
  def handle_call(:get_all_prices, _from, state) do
    {:reply, state.symbols, state}
  end

  @impl true
  def handle_call({:get_ohlcv, symbol, timeframe, count}, _from, state) do
    candles = generate_historical_candles(symbol, timeframe, count, state)
    {:reply, candles, state}
  end

  @impl true
  def handle_call(:market_status, _from, state) do
    status = %{
      open: state.market_open,
      simulate_hours: state.simulate_hours,
      next_open: if(state.market_open, do: nil, else: next_market_open()),
      next_close: if(state.market_open, do: next_market_close(), else: nil)
    }

    {:reply, status, state}
  end

  @impl true
  def handle_call(:market_open?, _from, state) do
    {:reply, state.market_open, state}
  end

  @impl true
  def handle_info(:update_prices, state) do
    # Check if market is open (or if we're not simulating hours)
    current_market_open = if state.simulate_hours, do: market_open_now?(), else: true

    # Update state and prices only if market is open
    state =
      if current_market_open do
        # Update all symbol prices
        updated_symbols = update_all_prices(state.symbols)

        # Broadcast updates
        broadcast_updates(updated_symbols)

        %{state | symbols: updated_symbols, market_open: true}
      else
        # Market closed - just update the status
        %{state | market_open: false}
      end

    # Schedule next update
    schedule_update()

    {:noreply, state}
  end

  # Private Functions

  defp initialize_symbols do
    %{
      "AAPL" => %{
        name: "Apple Inc.",
        price: 178.52,
        open: 177.00,
        high: 179.50,
        low: 176.80,
        volume: 52_300_000,
        change: 2.34,
        change_percent: 1.33
      },
      "MSFT" => %{
        name: "Microsoft Corporation",
        price: 412.75,
        open: 415.00,
        high: 416.20,
        low: 411.50,
        volume: 28_100_000,
        change: -3.21,
        change_percent: -0.77
      },
      "GOOGL" => %{
        name: "Alphabet Inc.",
        price: 145.63,
        open: 144.50,
        high: 146.10,
        low: 144.20,
        volume: 18_900_000,
        change: 1.87,
        change_percent: 1.30
      },
      "TSLA" => %{
        name: "Tesla, Inc.",
        price: 195.24,
        open: 198.00,
        high: 199.50,
        low: 194.80,
        volume: 103_500_000,
        change: -4.52,
        change_percent: -2.26
      },
      "NVDA" => %{
        name: "NVIDIA Corporation",
        price: 875.89,
        open: 870.00,
        high: 880.50,
        low: 868.20,
        volume: 42_700_000,
        change: 12.45,
        change_percent: 1.44
      },
      "SPY" => %{
        name: "SPDR S&P 500 ETF",
        price: 482.31,
        open: 481.50,
        high: 483.20,
        low: 480.90,
        volume: 67_200_000,
        change: 0.95,
        change_percent: 0.20
      }
    }
  end

  defp update_all_prices(symbols) do
    Enum.reduce(symbols, %{}, fn {symbol, data}, acc ->
      updated_data = update_price(data)
      Map.put(acc, symbol, updated_data)
    end)
  end

  defp update_price(data) do
    # Simulate realistic price movement
    # Use smaller movements for more stable simulation
    # 0.01% to 0.01%
    volatility = :rand.uniform(100) / 10000
    direction = if :rand.uniform() > 0.5, do: 1, else: -1

    price_change = data.price * volatility * direction
    new_price = Float.round(data.price + price_change, 2)

    # Update high/low
    new_high = max(data.high, new_price)
    new_low = min(data.low, new_price)

    # Calculate change from open
    change = Float.round(new_price - data.open, 2)
    change_percent = Float.round(change / data.open * 100, 2)

    # Simulate volume increase
    volume_change = :rand.uniform(100_000)
    new_volume = data.volume + volume_change

    %{
      data
      | price: new_price,
        high: new_high,
        low: new_low,
        volume: new_volume,
        change: change,
        change_percent: change_percent
    }
  end

  defp broadcast_updates(symbols) do
    # Broadcast to "all" topic
    Phoenix.PubSub.broadcast(@pubsub, "market_data:all", {:market_update, symbols})

    # Broadcast individual symbol updates
    Enum.each(symbols, fn {symbol, data} ->
      Phoenix.PubSub.broadcast(@pubsub, "market_data:#{symbol}", {:price_update, symbol, data})
    end)
  end

  defp schedule_update do
    Process.send_after(self(), :update_prices, @update_interval)
  end

  defp generate_historical_candles(symbol, timeframe, count, state) do
    symbol_data = Map.get(state.symbols, symbol)
    return_if_nil = []

    case symbol_data do
      nil ->
        return_if_nil

      data ->
        base_price = data.price

        # Generate time increment in seconds
        time_increment =
          case timeframe do
            "1m" -> 60
            "5m" -> 300
            "15m" -> 900
            "1h" -> 3600
            "4h" -> 14400
            "1d" -> 86400
            _ -> 900
          end

        # Start from current time and go backwards
        end_time = DateTime.utc_now() |> DateTime.to_unix()
        start_time = end_time - count * time_increment

        # Generate candles with realistic price movement
        {candles, _last_close} =
          Enum.reduce(0..(count - 1), {[], base_price}, fn i, {acc, prev_close} ->
            time = start_time + i * time_increment

            # Random price movement
            change_percent = (:rand.uniform(400) - 200) / 10000

            open = prev_close
            close = Float.round(open * (1 + change_percent), 2)

            # High and low with realistic wicks
            high = Float.round(max(open, close) * (1 + :rand.uniform(50) / 10000), 2)
            low = Float.round(min(open, close) * (1 - :rand.uniform(50) / 10000), 2)

            # Volume varies
            volume = :rand.uniform(1_000_000) + 500_000

            candle = %{
              time: time,
              open: open,
              high: high,
              low: low,
              close: close,
              volume: volume
            }

            {[candle | acc], close}
          end)

        Enum.reverse(candles)
    end
  end

  # Market Hours Helpers

  defp market_open_now? do
    # Get current time in UTC and shift to ET (approximate)
    # For simplicity, we use EST offset (UTC-5). In production, you'd want a proper timezone library.
    now_utc = DateTime.utc_now()
    # Eastern Standard Time
    et_offset_hours = -5

    # Shift to ET
    now_et = DateTime.add(now_utc, et_offset_hours * 3600, :second)
    day_of_week = Date.day_of_week(now_et)

    # Weekend check (Saturday = 6, Sunday = 7)
    if day_of_week in [6, 7] do
      false
    else
      # Check if current time is within market hours
      et_hour = now_et.hour
      et_minute = now_et.minute

      # Convert to minutes since midnight for easier comparison
      current_minutes = et_hour * 60 + et_minute
      market_open_minutes = @market_open_hour * 60 + @market_open_minute
      market_close_minutes = @market_close_hour * 60 + @market_close_minute

      current_minutes >= market_open_minutes and current_minutes < market_close_minutes
    end
  end

  defp next_market_open do
    now_utc = DateTime.utc_now()
    et_offset_hours = -5

    now_et = DateTime.add(now_utc, et_offset_hours * 3600, :second)
    day_of_week = Date.day_of_week(now_et)

    # Calculate days until next weekday
    days_to_add =
      cond do
        # Friday after close or Saturday -> Monday
        day_of_week == 5 -> check_if_after_close_et(now_et, 3)
        day_of_week == 6 -> 2
        # Sunday -> Monday
        day_of_week == 7 -> 1
        # Weekday after close -> next day
        true -> check_if_after_close_et(now_et, 1)
      end

    next_open_date = Date.add(now_et, days_to_add)

    # Create datetime at market open in ET, then convert back to UTC
    {:ok, next_open_et} =
      DateTime.new(
        next_open_date,
        Time.new!(@market_open_hour, @market_open_minute, 0),
        "Etc/UTC"
      )

    # Shift back to UTC
    DateTime.add(next_open_et, -et_offset_hours * 3600, :second)
  end

  defp next_market_close do
    now_utc = DateTime.utc_now()
    et_offset_hours = -5

    now_et = DateTime.add(now_utc, et_offset_hours * 3600, :second)

    {:ok, today_close_et} =
      DateTime.new(
        DateTime.to_date(now_et),
        Time.new!(@market_close_hour, @market_close_minute, 0),
        "Etc/UTC"
      )

    # Shift back to UTC
    DateTime.add(today_close_et, -et_offset_hours * 3600, :second)
  end

  defp check_if_after_close_et(now_et, days_if_after) do
    et_hour = now_et.hour
    et_minute = now_et.minute

    current_minutes = et_hour * 60 + et_minute
    market_close_minutes = @market_close_hour * 60 + @market_close_minute

    if current_minutes >= market_close_minutes do
      days_if_after
    else
      0
    end
  end
end
