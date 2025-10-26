defmodule PilotDeskWeb.DashboardLive do
  use PilotDeskWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Dashboard")
     |> assign(:current_mode, :sandbox)
     |> assign(:current_page, :dashboard)
     |> assign_mock_data()}
  end

  defp assign_mock_data(socket) do
    socket
    |> assign(:portfolio, mock_portfolio())
    |> assign(:recent_trades, mock_recent_trades())
    |> assign(:active_positions, mock_active_positions())
    |> assign(:signals, mock_signals())
    |> assign(:performance, mock_performance())
  end

  defp mock_portfolio do
    %{
      equity: 105_432.50,
      buying_power: 210_865.00,
      cash: 52_716.25,
      daily_pnl: 1_234.50,
      daily_pnl_percent: 1.18,
      total_pnl: 5_432.50,
      total_pnl_percent: 5.43
    }
  end

  defp mock_recent_trades do
    [
      %{
        id: 1,
        symbol: "AAPL",
        side: :buy,
        quantity: 50,
        price: 178.25,
        time: ~U[2025-01-26 14:32:00Z],
        pnl: nil
      },
      %{
        id: 2,
        symbol: "MSFT",
        side: :sell,
        quantity: 30,
        price: 412.50,
        time: ~U[2025-01-26 13:15:00Z],
        pnl: 245.00
      },
      %{
        id: 3,
        symbol: "TSLA",
        side: :buy,
        quantity: 20,
        price: 195.75,
        time: ~U[2025-01-26 11:20:00Z],
        pnl: nil
      },
      %{
        id: 4,
        symbol: "NVDA",
        side: :sell,
        quantity: 15,
        price: 875.30,
        time: ~U[2025-01-26 10:05:00Z],
        pnl: -125.50
      }
    ]
  end

  defp mock_active_positions do
    [
      %{
        symbol: "AAPL",
        quantity: 50,
        entry_price: 178.25,
        current_price: 180.50,
        unrealized_pnl: 112.50,
        pnl_percent: 1.26
      },
      %{
        symbol: "TSLA",
        quantity: 20,
        entry_price: 195.75,
        current_price: 192.30,
        unrealized_pnl: -69.00,
        pnl_percent: -1.76
      },
      %{
        symbol: "GOOGL",
        quantity: 40,
        entry_price: 142.80,
        current_price: 145.20,
        unrealized_pnl: 96.00,
        pnl_percent: 1.68
      }
    ]
  end

  defp mock_signals do
    [
      %{
        id: 1,
        symbol: "SPY",
        type: :buy,
        confidence: 0.85,
        price_target: 485.00,
        reason: "EMA crossover + RSI oversold",
        time: ~U[2025-01-26 15:20:00Z]
      },
      %{
        id: 2,
        symbol: "QQQ",
        type: :sell,
        confidence: 0.72,
        price_target: 425.00,
        reason: "Resistance at 430 + volume declining",
        time: ~U[2025-01-26 15:10:00Z]
      },
      %{
        id: 3,
        symbol: "AMD",
        type: :buy,
        confidence: 0.68,
        price_target: 175.00,
        reason: "Breakout from consolidation",
        time: ~U[2025-01-26 14:45:00Z]
      }
    ]
  end

  defp mock_performance do
    %{
      win_rate: 67.5,
      avg_win: 425.30,
      avg_loss: 180.50,
      profit_factor: 2.36,
      total_trades: 47
    }
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_mode={@current_mode} current_page={@current_page}>
      <div class="space-y-6">
        <%!-- Header --%>
        <div class="flex items-center justify-between">
          <h1 class="text-3xl font-bold text-gray-900 dark:text-gray-100">
            Dashboard
          </h1>
          <div class="text-sm text-gray-500 dark:text-gray-400">
            Last updated: {Calendar.strftime(DateTime.utc_now(), "%I:%M %p")}
          </div>
        </div>

        <%!-- Portfolio Summary Stats --%>
        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
          <.stat_card
            label="Total Equity"
            value={"$#{format_number(@portfolio.equity)}"}
            change={@portfolio.total_pnl}
            change_percent={@portfolio.total_pnl_percent}
            icon="hero-chart-bar"
          />

          <.stat_card
            label="Buying Power"
            value={"$#{format_number(@portfolio.buying_power)}"}
            icon="hero-currency-dollar"
          />

          <.stat_card
            label="Daily P&L"
            value={"$#{format_number(@portfolio.daily_pnl)}"}
            change={@portfolio.daily_pnl}
            change_percent={@portfolio.daily_pnl_percent}
            icon="hero-arrow-trending-up"
          />

          <.stat_card
            label="Cash Balance"
            value={"$#{format_number(@portfolio.cash)}"}
            icon="hero-banknotes"
          />
        </div>

        <%!-- Main Content Grid --%>
        <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
          <%!-- Active Positions --%>
          <div class="lg:col-span-2 bg-white dark:bg-gray-800 rounded-lg shadow">
            <div class="px-6 py-4 border-b border-gray-200 dark:border-gray-700">
              <h2 class="text-lg font-semibold text-gray-900 dark:text-gray-100">
                Active Positions
              </h2>
            </div>
            <div class="p-6">
              <div class="space-y-3">
                <%= for position <- @active_positions do %>
                  <.position_card position={position} />
                <% end %>
              </div>
            </div>
          </div>

          <%!-- Signals Feed --%>
          <div class="bg-white dark:bg-gray-800 rounded-lg shadow">
            <div class="px-6 py-4 border-b border-gray-200 dark:border-gray-700">
              <h2 class="text-lg font-semibold text-gray-900 dark:text-gray-100">
                Recent Signals
              </h2>
            </div>
            <div class="p-6">
              <div class="space-y-3">
                <%= for signal <- @signals do %>
                  <.signal_card signal={signal} />
                <% end %>
              </div>
            </div>
          </div>
        </div>

        <%!-- Recent Trades & Performance --%>
        <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
          <%!-- Recent Trades --%>
          <div class="lg:col-span-2 bg-white dark:bg-gray-800 rounded-lg shadow">
            <div class="px-6 py-4 border-b border-gray-200 dark:border-gray-700">
              <h2 class="text-lg font-semibold text-gray-900 dark:text-gray-100">
                Recent Trades
              </h2>
            </div>
            <div class="overflow-x-auto">
              <table class="w-full">
                <thead class="bg-gray-50 dark:bg-gray-900">
                  <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase">
                      Symbol
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase">
                      Side
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase">
                      Qty
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase">
                      Price
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase">
                      Time
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase">
                      P&L
                    </th>
                  </tr>
                </thead>
                <tbody class="divide-y divide-gray-200 dark:divide-gray-700">
                  <%= for trade <- @recent_trades do %>
                    <tr class="hover:bg-gray-50 dark:hover:bg-gray-700 transition-colors">
                      <td class="px-6 py-4 font-medium text-gray-900 dark:text-gray-100">
                        {trade.symbol}
                      </td>
                      <td class="px-6 py-4">
                        <span class={[
                          "px-2 py-1 text-xs font-medium rounded-full",
                          trade.side == :buy &&
                            "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-200",
                          trade.side == :sell &&
                            "bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-200"
                        ]}>
                          {String.upcase(to_string(trade.side))}
                        </span>
                      </td>
                      <td class="px-6 py-4 text-gray-700 dark:text-gray-300">{trade.quantity}</td>
                      <td class="px-6 py-4 text-gray-700 dark:text-gray-300">${trade.price}</td>
                      <td class="px-6 py-4 text-gray-500 dark:text-gray-400 text-sm">
                        {Calendar.strftime(trade.time, "%I:%M %p")}
                      </td>
                      <td class="px-6 py-4">
                        <%= if trade.pnl do %>
                          <span class={[
                            "font-medium",
                            trade.pnl >= 0 && "text-green-600 dark:text-green-400",
                            trade.pnl < 0 && "text-red-600 dark:text-red-400"
                          ]}>
                            {if trade.pnl >= 0, do: "+"}${trade.pnl}
                          </span>
                        <% else %>
                          <span class="text-gray-400">-</span>
                        <% end %>
                      </td>
                    </tr>
                  <% end %>
                </tbody>
              </table>
            </div>
          </div>

          <%!-- Performance Metrics --%>
          <div class="bg-white dark:bg-gray-800 rounded-lg shadow">
            <div class="px-6 py-4 border-b border-gray-200 dark:border-gray-700">
              <h2 class="text-lg font-semibold text-gray-900 dark:text-gray-100">
                Performance
              </h2>
            </div>
            <div class="p-6 space-y-4">
              <.metric_row label="Win Rate" value={"#{@performance.win_rate}%"} />
              <.metric_row label="Avg Win" value={"$#{@performance.avg_win}"} positive />
              <.metric_row label="Avg Loss" value={"$#{@performance.avg_loss}"} negative />
              <.metric_row label="Profit Factor" value={@performance.profit_factor} />
              <.metric_row label="Total Trades" value={@performance.total_trades} />
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  # Helper to format numbers with commas
  defp format_number(number) when is_float(number) do
    number
    |> :erlang.float_to_binary(decimals: 2)
    |> add_commas()
  end

  defp format_number(number) when is_integer(number) do
    number
    |> Integer.to_string()
    |> add_commas()
  end

  defp add_commas(num_string) do
    [integer_part | decimal_part] = String.split(num_string, ".")

    integer_with_commas =
      integer_part
      |> String.graphemes()
      |> Enum.reverse()
      |> Enum.chunk_every(3)
      |> Enum.map(&Enum.reverse/1)
      |> Enum.reverse()
      |> Enum.map(&Enum.join/1)
      |> Enum.join(",")

    case decimal_part do
      [] -> integer_with_commas
      [dec] -> "#{integer_with_commas}.#{dec}"
    end
  end

  # Stat Card Component
  attr :label, :string, required: true
  attr :value, :string, required: true
  attr :change, :float, default: nil
  attr :change_percent, :float, default: nil
  attr :icon, :string, required: true

  defp stat_card(assigns) do
    ~H"""
    <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-6 hover:shadow-lg transition-shadow">
      <div class="flex items-center justify-between mb-2">
        <span class="text-sm font-medium text-gray-500 dark:text-gray-400">{@label}</span>
        <.icon name={@icon} class="w-5 h-5 text-gray-400" />
      </div>
      <div class="text-2xl font-bold text-gray-900 dark:text-gray-100">
        {@value}
      </div>
      <%= if @change do %>
        <div class={[
          "mt-2 text-sm font-medium flex items-center gap-1",
          @change >= 0 && "text-green-600 dark:text-green-400",
          @change < 0 && "text-red-600 dark:text-red-400"
        ]}>
          <.icon name={if @change >= 0, do: "hero-arrow-up", else: "hero-arrow-down"} class="w-4 h-4" />
          {if @change >= 0, do: "+"}${abs(@change)} ({if @change_percent >= 0, do: "+"}#{@change_percent}%)
        </div>
      <% end %>
    </div>
    """
  end

  # Position Card Component
  attr :position, :map, required: true

  defp position_card(assigns) do
    ~H"""
    <div class="flex items-center justify-between p-4 bg-gray-50 dark:bg-gray-900 rounded-lg hover:bg-gray-100 dark:hover:bg-gray-800 transition-colors">
      <div class="flex-1">
        <div class="font-semibold text-gray-900 dark:text-gray-100">{@position.symbol}</div>
        <div class="text-sm text-gray-500 dark:text-gray-400">
          {@position.quantity} shares @ ${@position.entry_price}
        </div>
      </div>
      <div class="text-right">
        <div class="font-medium text-gray-900 dark:text-gray-100">
          ${@position.current_price}
        </div>
        <div class={[
          "text-sm font-medium",
          @position.unrealized_pnl >= 0 && "text-green-600 dark:text-green-400",
          @position.unrealized_pnl < 0 && "text-red-600 dark:text-red-400"
        ]}>
          {if @position.unrealized_pnl >= 0, do: "+"}${@position.unrealized_pnl} ({if @position.pnl_percent >=
                                                                                        0,
                                                                                      do: "+"}#{@position.pnl_percent}%)
        </div>
      </div>
    </div>
    """
  end

  # Signal Card Component
  attr :signal, :map, required: true

  defp signal_card(assigns) do
    ~H"""
    <div class="p-4 border border-gray-200 dark:border-gray-700 rounded-lg hover:border-blue-300 dark:hover:border-blue-600 transition-colors">
      <div class="flex items-start justify-between mb-2">
        <div>
          <span class="font-semibold text-gray-900 dark:text-gray-100">{@signal.symbol}</span>
          <span class={[
            "ml-2 px-2 py-0.5 text-xs font-medium rounded",
            @signal.type == :buy &&
              "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-200",
            @signal.type == :sell && "bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-200"
          ]}>
            {String.upcase(to_string(@signal.type))}
          </span>
        </div>
        <div class="text-sm font-medium text-blue-600 dark:text-blue-400">
          {round(@signal.confidence * 100)}%
        </div>
      </div>
      <div class="text-sm text-gray-600 dark:text-gray-400 mb-2">
        Target: ${@signal.price_target}
      </div>
      <div class="text-xs text-gray-500 dark:text-gray-500">
        {@signal.reason}
      </div>
    </div>
    """
  end

  # Metric Row Component
  attr :label, :string, required: true
  attr :value, :any, required: true
  attr :positive, :boolean, default: false
  attr :negative, :boolean, default: false

  defp metric_row(assigns) do
    ~H"""
    <div class="flex items-center justify-between">
      <span class="text-sm text-gray-600 dark:text-gray-400">{@label}</span>
      <span class={[
        "text-sm font-medium",
        @positive && "text-green-600 dark:text-green-400",
        @negative && "text-red-600 dark:text-red-400",
        !@positive && !@negative && "text-gray-900 dark:text-gray-100"
      ]}>
        {@value}
      </span>
    </div>
    """
  end

  @impl true
  def handle_event("change_mode", %{"mode" => mode}, socket) do
    mode_atom = String.to_existing_atom(mode)
    {:noreply, assign(socket, :current_mode, mode_atom)}
  end
end
