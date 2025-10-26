defmodule PilotDeskWeb.ChartsLive do
  use PilotDeskWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    # Subscribe to real-time market data updates if connected
    if connected?(socket) do
      PilotDesk.MarketData.Server.subscribe_all()
    end

    # Get initial chart data from MarketData server
    chart_data = PilotDesk.MarketData.Server.get_ohlcv("AAPL", "15m", 26)

    {:ok,
     socket
     |> assign(:page_title, "Charts")
     |> assign(:current_mode, :sandbox)
     |> assign(:current_page, :charts)
     |> assign(:selected_symbol, "AAPL")
     |> assign(:selected_timeframe, "15m")
     |> assign(:chart_data, chart_data)
     |> assign(:current_price, get_current_price(chart_data))
     |> assign(:indicators, %{
       rsi: 64.2,
       macd: 1.23,
       macd_signal: 0.98,
       bb_upper: 182.50,
       bb_middle: 178.52,
       bb_lower: 174.54
     })}
  end

  @impl true
  def handle_event("change_symbol", %{"symbol" => symbol}, socket) do
    # Get appropriate candle count for current timeframe
    candle_count = get_candle_count(socket.assigns.selected_timeframe)

    chart_data =
      PilotDesk.MarketData.Server.get_ohlcv(
        symbol,
        socket.assigns.selected_timeframe,
        candle_count
      )

    {:noreply,
     socket
     |> assign(:selected_symbol, symbol)
     |> assign(:chart_data, chart_data)
     |> assign(:current_price, get_current_price(chart_data))
     |> push_event("update-chart", %{data: chart_data})}
  end

  @impl true
  def handle_event("change_timeframe", %{"timeframe" => timeframe}, socket) do
    candle_count = get_candle_count(timeframe)

    chart_data =
      PilotDesk.MarketData.Server.get_ohlcv(
        socket.assigns.selected_symbol,
        timeframe,
        candle_count
      )

    {:noreply,
     socket
     |> assign(:selected_timeframe, timeframe)
     |> assign(:chart_data, chart_data)
     |> assign(:current_price, get_current_price(chart_data))
     |> push_event("update-chart", %{data: chart_data})}
  end

  @impl true
  def handle_event("change_mode", %{"mode" => mode}, socket) do
    mode_atom = String.to_existing_atom(mode)
    {:noreply, assign(socket, :current_mode, mode_atom)}
  end

  @impl true
  def handle_info({:market_update, market_data}, socket) do
    # Update current price and push real-time candle update if we're watching this symbol
    socket =
      case Map.get(market_data, socket.assigns.selected_symbol) do
        nil ->
          socket

        data ->
          # Round current time to the selected timeframe bucket
          # This ensures we update the CURRENT candle, not create a new one every second
          bucket_time = get_candle_bucket_time(socket.assigns.selected_timeframe)

          candle = %{
            time: bucket_time,
            open: data.open,
            high: data.high,
            low: data.low,
            close: data.price,
            volume: data.volume
          }

          socket
          |> assign(:current_price, data.price)
          |> push_event("realtime-update", %{candle: candle})
      end

    {:noreply, socket}
  end

  defp get_candle_count(timeframe) do
    case timeframe do
      # 6.5 hours of trading
      "1m" -> 390
      # 6.5 hours
      "5m" -> 78
      # 6.5 hours
      "15m" -> 26
      # Last 7 hours
      "1h" -> 7
      # Last 24 hours
      "4h" -> 6
      # Last 30 days
      "1d" -> 30
      _ -> 26
    end
  end

  defp get_current_price(chart_data) do
    case List.last(chart_data) do
      nil -> 0.0
      candle -> candle.close
    end
  end

  defp get_candle_bucket_time(timeframe) do
    now = DateTime.utc_now() |> DateTime.to_unix()

    # Get bucket size in seconds
    bucket_size =
      case timeframe do
        "1m" -> 60
        "5m" -> 300
        "15m" -> 900
        "1h" -> 3600
        "4h" -> 14400
        "1d" -> 86400
        _ -> 900
      end

    # Round down to the start of the current bucket
    div(now, bucket_size) * bucket_size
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
                    @selected_symbol != symbol &&
                      "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300 hover:bg-gray-200 dark:hover:bg-gray-600"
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
                  @selected_timeframe != tf &&
                    "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300 hover:bg-gray-200 dark:hover:bg-gray-600"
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
            phx-update="ignore"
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
                  (@indicators.rsi >= 30 and @indicators.rsi <= 70) &&
                    "text-gray-900 dark:text-gray-100"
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
                <span class="text-sm text-gray-600 dark:text-gray-400">Current Price</span>
                <span class="text-lg font-bold text-blue-600 dark:text-blue-400">
                  ${:erlang.float_to_binary(@current_price, decimals: 2)}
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
            <.icon
              name="hero-information-circle"
              class="w-5 h-5 text-blue-600 dark:text-blue-400 mt-0.5"
            />
            <div class="text-sm text-blue-800 dark:text-blue-200">
              <p class="font-medium mb-1">Chart Controls</p>
              <p>
                Use mouse wheel to zoom, click and drag to pan. Select different symbols and timeframes above to update the chart.
              </p>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
