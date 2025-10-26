defmodule PilotDeskWeb.ChartsLive do
  use PilotDeskWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Charts")
     |> assign(:current_mode, :sandbox)
     |> assign(:current_page, :charts)
     |> assign(:selected_symbol, "AAPL")
     |> assign(:selected_timeframe, "15m")
     |> assign(:chart_data, generate_mock_ohlcv("AAPL", "15m"))
     |> assign(:indicators, %{
       rsi: 64.2,
       macd: 1.23,
       macd_signal: 0.98,
       bb_upper: 182.50,
       bb_middle: 178.52,
       bb_lower: 174.54
     })}
  end

  defp generate_mock_ohlcv(symbol, timeframe) do
    # Generate realistic OHLCV data for the past trading session
    base_price = case symbol do
      "AAPL" -> 178.00
      "MSFT" -> 412.00
      "GOOGL" -> 145.00
      "TSLA" -> 195.00
      "NVDA" -> 875.00
      _ -> 100.00
    end

    candle_count = case timeframe do
      "1m" -> 390   # 6.5 hours of trading
      "5m" -> 78    # 6.5 hours
      "15m" -> 26   # 6.5 hours
      "1h" -> 7     # Last 7 hours
      "4h" -> 6     # Last 24 hours
      "1d" -> 30    # Last 30 days
      _ -> 26
    end

    # Generate time increment in seconds
    time_increment = case timeframe do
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
    start_time = end_time - (candle_count * time_increment)

    # Generate candles with realistic price movement
    {candles, _last_close} = Enum.reduce(0..(candle_count - 1), {[], base_price}, fn i, {acc, prev_close} ->
      time = start_time + (i * time_increment)

      # Random price movement (-2% to +2%)
      change_percent = (:rand.uniform(400) - 200) / 10000

      open = prev_close
      close = Float.round(open * (1 + change_percent), 2)

      # High and low with realistic wicks
      high = Float.round(max(open, close) * (1 + :rand.uniform(50) / 10000), 2)
      low = Float.round(min(open, close) * (1 - :rand.uniform(50) / 10000), 2)

      # Volume varies
      volume = :rand.uniform(1000000) + 500000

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

  @impl true
  def handle_event("change_symbol", %{"symbol" => symbol}, socket) do
    chart_data = generate_mock_ohlcv(symbol, socket.assigns.selected_timeframe)

    {:noreply,
     socket
     |> assign(:selected_symbol, symbol)
     |> assign(:chart_data, chart_data)
     |> push_event("update-chart", %{data: chart_data})}
  end

  @impl true
  def handle_event("change_timeframe", %{"timeframe" => timeframe}, socket) do
    chart_data = generate_mock_ohlcv(socket.assigns.selected_symbol, timeframe)

    {:noreply,
     socket
     |> assign(:selected_timeframe, timeframe)
     |> assign(:chart_data, chart_data)
     |> push_event("update-chart", %{data: chart_data})}
  end

  @impl true
  def handle_event("change_mode", %{"mode" => mode}, socket) do
    mode_atom = String.to_existing_atom(mode)
    {:noreply, assign(socket, :current_mode, mode_atom)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_mode={@current_mode} current_page={@current_page}>
      <div class="space-y-4">
        <%!-- Header with Symbol and Timeframe Selectors --%>
        <div class="flex items-center justify-between">
          <div class="flex items-center gap-4">
            <h1 class="text-3xl font-bold text-gray-900 dark:text-gray-100">
              Charts
            </h1>

            <%!-- Symbol Selector --%>
            <div class="flex items-center gap-2">
              <span class="text-sm text-gray-500 dark:text-gray-400">Symbol:</span>
              <div class="flex gap-1">
                <button
                  :for={symbol <- ["AAPL", "MSFT", "GOOGL", "TSLA", "NVDA"]}
                  phx-click="change_symbol"
                  phx-value-symbol={symbol}
                  class={[
                    "px-3 py-1 text-sm font-medium rounded transition-colors",
                    @selected_symbol == symbol && "bg-blue-600 text-white",
                    @selected_symbol != symbol && "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300 hover:bg-gray-200 dark:hover:bg-gray-600"
                  ]}
                >
                  {symbol}
                </button>
              </div>
            </div>
          </div>

          <%!-- Timeframe Selector --%>
          <div class="flex items-center gap-2">
            <span class="text-sm text-gray-500 dark:text-gray-400">Timeframe:</span>
            <div class="flex gap-1">
              <button
                :for={tf <- ["1m", "5m", "15m", "1h", "4h", "1d"]}
                phx-click="change_timeframe"
                phx-value-timeframe={tf}
                class={[
                  "px-3 py-1 text-sm font-medium rounded transition-colors",
                  @selected_timeframe == tf && "bg-blue-600 text-white",
                  @selected_timeframe != tf && "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300 hover:bg-gray-200 dark:hover:bg-gray-600"
                ]}
              >
                {tf}
              </button>
            </div>
          </div>
        </div>

        <%!-- Chart Container --%>
        <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-4">
          <div
            id="chart-container"
            phx-hook="TradingChart"
            data-chart-data={Jason.encode!(@chart_data)}
            class="w-full"
            style="height: 600px;"
          >
          </div>
        </div>

        <%!-- Technical Indicators Panel --%>
        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-4">
            <h3 class="text-sm font-medium text-gray-500 dark:text-gray-400 mb-3">
              Momentum Indicators
            </h3>
            <div class="space-y-2">
              <div class="flex justify-between items-center">
                <span class="text-sm text-gray-600 dark:text-gray-400">RSI (14)</span>
                <span class={[
                  "text-sm font-semibold",
                  @indicators.rsi > 70 && "text-red-600 dark:text-red-400",
                  @indicators.rsi < 30 && "text-green-600 dark:text-green-400",
                  @indicators.rsi >= 30 and @indicators.rsi <= 70 && "text-gray-900 dark:text-gray-100"
                ]}>
                  {@indicators.rsi}
                </span>
              </div>
              <div class="flex justify-between items-center">
                <span class="text-sm text-gray-600 dark:text-gray-400">MACD</span>
                <span class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                  {@indicators.macd}
                </span>
              </div>
              <div class="flex justify-between items-center">
                <span class="text-sm text-gray-600 dark:text-gray-400">Signal</span>
                <span class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                  {@indicators.macd_signal}
                </span>
              </div>
            </div>
          </div>

          <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-4">
            <h3 class="text-sm font-medium text-gray-500 dark:text-gray-400 mb-3">
              Bollinger Bands
            </h3>
            <div class="space-y-2">
              <div class="flex justify-between items-center">
                <span class="text-sm text-gray-600 dark:text-gray-400">Upper</span>
                <span class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                  ${@indicators.bb_upper}
                </span>
              </div>
              <div class="flex justify-between items-center">
                <span class="text-sm text-gray-600 dark:text-gray-400">Middle (SMA)</span>
                <span class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                  ${@indicators.bb_middle}
                </span>
              </div>
              <div class="flex justify-between items-center">
                <span class="text-sm text-gray-600 dark:text-gray-400">Lower</span>
                <span class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                  ${@indicators.bb_lower}
                </span>
              </div>
            </div>
          </div>

          <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-4">
            <h3 class="text-sm font-medium text-gray-500 dark:text-gray-400 mb-3">
              Chart Info
            </h3>
            <div class="space-y-2">
              <div class="flex justify-between items-center">
                <span class="text-sm text-gray-600 dark:text-gray-400">Symbol</span>
                <span class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                  {@selected_symbol}
                </span>
              </div>
              <div class="flex justify-between items-center">
                <span class="text-sm text-gray-600 dark:text-gray-400">Timeframe</span>
                <span class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                  {@selected_timeframe}
                </span>
              </div>
              <div class="flex justify-between items-center">
                <span class="text-sm text-gray-600 dark:text-gray-400">Candles</span>
                <span class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                  {length(@chart_data)}
                </span>
              </div>
            </div>
          </div>
        </div>

        <%!-- Chart Instructions --%>
        <div class="bg-blue-50 dark:bg-blue-900/20 border border-blue-200 dark:border-blue-800 rounded-lg p-4">
          <div class="flex items-start gap-3">
            <.icon name="hero-information-circle" class="w-5 h-5 text-blue-600 dark:text-blue-400 mt-0.5" />
            <div class="text-sm text-blue-800 dark:text-blue-200">
              <p class="font-medium mb-1">Chart Controls</p>
              <p>Use mouse wheel to zoom, click and drag to pan. Select different symbols and timeframes above to update the chart.</p>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
