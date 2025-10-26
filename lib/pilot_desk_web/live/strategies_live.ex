defmodule PilotDeskWeb.StrategiesLive do
  use PilotDeskWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    strategies = mock_strategies()

    {:ok,
     socket
     |> assign(:page_title, "Strategies")
     |> assign(:current_mode, :sandbox)
     |> assign(:current_page, :strategies)
     |> assign(:filter, :all)
     |> assign(:show_form, false)
     |> assign(
       :strategy_form,
       to_form(%{"name" => "", "description" => "", "type" => "momentum"}, as: :strategy)
     )
     |> assign(:strategies_map, Map.new(strategies, fn strategy -> {strategy.id, strategy} end))
     |> assign(:strategy_count, length(strategies))
     |> assign(:active_count, Enum.count(strategies, fn s -> s.status == :active end))
     |> stream(:strategies, strategies)}
  end

  defp mock_strategies do
    [
      %{
        id: "strat_1",
        name: "Momentum Breakout",
        description:
          "Identifies stocks breaking out above resistance with strong volume confirmation",
        type: :momentum,
        status: :active,
        parameters: %{
          volume_threshold: "2x average",
          price_change: "3% above resistance",
          timeframe: "15min",
          min_price: "$10"
        },
        performance: %{
          total_signals: 147,
          win_rate: 64.2,
          avg_gain: 2.8,
          avg_loss: -1.2,
          profit_factor: 1.87
        },
        created_at: ~U[2025-01-15 10:00:00Z],
        last_signal: ~U[2025-01-26 09:15:00Z]
      },
      %{
        id: "strat_2",
        name: "Mean Reversion",
        description: "Trades oversold/overbought conditions using RSI and Bollinger Bands",
        type: :mean_reversion,
        status: :active,
        parameters: %{
          rsi_oversold: "30",
          rsi_overbought: "70",
          bollinger_deviation: "2",
          timeframe: "1h"
        },
        performance: %{
          total_signals: 89,
          win_rate: 58.4,
          avg_gain: 1.9,
          avg_loss: -1.1,
          profit_factor: 1.42
        },
        created_at: ~U[2025-01-12 14:30:00Z],
        last_signal: ~U[2025-01-26 08:00:00Z]
      },
      %{
        id: "strat_3",
        name: "Trend Following",
        description:
          "Follows established trends using moving average crossovers and momentum indicators",
        type: :trend,
        status: :active,
        parameters: %{
          fast_ma: "20",
          slow_ma: "50",
          adr_filter: "1.5%",
          trend_strength: "ADX > 25"
        },
        performance: %{
          total_signals: 203,
          win_rate: 52.7,
          avg_gain: 3.4,
          avg_loss: -1.5,
          profit_factor: 1.68
        },
        created_at: ~U[2025-01-10 09:00:00Z],
        last_signal: ~U[2025-01-26 08:30:00Z]
      },
      %{
        id: "strat_4",
        name: "Support Bounce",
        description: "Buys at key support levels with confirmation from candlestick patterns",
        type: :support_resistance,
        status: :inactive,
        parameters: %{
          lookback_period: "20 days",
          support_touches: "3 minimum",
          confirmation_pattern: "hammer, bullish engulfing",
          timeframe: "daily"
        },
        performance: %{
          total_signals: 45,
          win_rate: 60.0,
          avg_gain: 2.1,
          avg_loss: -1.3,
          profit_factor: 1.55
        },
        created_at: ~U[2025-01-08 11:00:00Z],
        last_signal: ~U[2025-01-24 16:00:00Z]
      },
      %{
        id: "strat_5",
        name: "Gap Fill",
        description: "Trades stocks that gap up/down at open, expecting them to fill the gap",
        type: :gap,
        status: :inactive,
        parameters: %{
          min_gap: "2%",
          max_gap: "5%",
          volume_requirement: "Above average",
          entry_timing: "First 30min"
        },
        performance: %{
          total_signals: 67,
          win_rate: 55.2,
          avg_gain: 1.6,
          avg_loss: -1.0,
          profit_factor: 1.31
        },
        created_at: ~U[2025-01-05 08:00:00Z],
        last_signal: ~U[2025-01-22 09:30:00Z]
      }
    ]
  end

  @impl true
  def handle_event("toggle_form", _params, socket) do
    {:noreply, assign(socket, :show_form, !socket.assigns.show_form)}
  end

  @impl true
  def handle_event("filter_strategies", %{"filter" => filter}, socket) do
    filter_atom = String.to_existing_atom(filter)
    {:noreply, assign(socket, :filter, filter_atom)}
  end

  @impl true
  def handle_event("toggle_status", %{"strategy_id" => strategy_id}, socket) do
    case Map.get(socket.assigns.strategies_map, strategy_id) do
      nil ->
        {:noreply, socket}

      strategy ->
        new_status = if strategy.status == :active, do: :inactive, else: :active
        updated_strategy = %{strategy | status: new_status}

        new_active_count =
          if new_status == :active do
            socket.assigns.active_count + 1
          else
            socket.assigns.active_count - 1
          end

        {:noreply,
         socket
         |> assign(
           :strategies_map,
           Map.put(socket.assigns.strategies_map, strategy_id, updated_strategy)
         )
         |> assign(:active_count, new_active_count)
         |> stream_insert(:strategies, updated_strategy)
         |> put_flash(
           :info,
           "Strategy #{if new_status == :active, do: "activated", else: "deactivated"}"
         )}
    end
  end

  @impl true
  def handle_event("create_strategy", %{"strategy" => strategy_params}, socket) do
    name = strategy_params["name"]
    description = strategy_params["description"]
    type = strategy_params["type"]

    if name != "" and description != "" do
      new_strategy = %{
        id: "strat_#{System.unique_integer([:positive])}",
        name: name,
        description: description,
        type: String.to_existing_atom(type),
        status: :inactive,
        parameters: %{},
        performance: %{
          total_signals: 0,
          win_rate: 0.0,
          avg_gain: 0.0,
          avg_loss: 0.0,
          profit_factor: 0.0
        },
        created_at: DateTime.utc_now(),
        last_signal: nil
      }

      {:noreply,
       socket
       |> assign(
         :strategies_map,
         Map.put(socket.assigns.strategies_map, new_strategy.id, new_strategy)
       )
       |> assign(:strategy_count, socket.assigns.strategy_count + 1)
       |> stream_insert(:strategies, new_strategy, at: 0)
       |> assign(:show_form, false)
       |> assign(
         :strategy_form,
         to_form(%{"name" => "", "description" => "", "type" => "momentum"}, as: :strategy)
       )
       |> put_flash(:info, "Strategy created")}
    else
      {:noreply, put_flash(socket, :error, "Please fill in all fields")}
    end
  end

  @impl true
  def handle_event("delete_strategy", %{"strategy_id" => strategy_id}, socket) do
    case Map.get(socket.assigns.strategies_map, strategy_id) do
      nil ->
        {:noreply, socket}

      strategy ->
        new_active_count =
          if strategy.status == :active do
            socket.assigns.active_count - 1
          else
            socket.assigns.active_count
          end

        {:noreply,
         socket
         |> assign(:strategies_map, Map.delete(socket.assigns.strategies_map, strategy_id))
         |> assign(:strategy_count, socket.assigns.strategy_count - 1)
         |> assign(:active_count, new_active_count)
         |> stream_delete(:strategies, strategy)
         |> put_flash(:info, "Strategy deleted")}
    end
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
      <div class="space-y-6">
        <%!-- Header --%>
        <div class="flex items-center justify-between">
          <div>
            <h1 class="text-3xl font-bold text-gray-900 dark:text-gray-100">
              Trading Strategies
            </h1>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">
              {@active_count} active · {@strategy_count} total
            </p>
          </div>
          <button
            phx-click="toggle_form"
            class="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors flex items-center gap-2"
          >
            <.icon name="hero-plus" class="w-5 h-5" /> New Strategy
          </button>
        </div>

        <%!-- Strategy Creation Form --%>
        <div :if={@show_form} class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
          <div class="flex items-center justify-between mb-4">
            <h2 class="text-xl font-semibold text-gray-900 dark:text-gray-100">
              Create New Strategy
            </h2>
            <button
              phx-click="toggle_form"
              class="text-gray-400 hover:text-gray-600 dark:hover:text-gray-300"
            >
              <.icon name="hero-x-mark" class="w-6 h-6" />
            </button>
          </div>
          <.form for={@strategy_form} phx-submit="create_strategy" class="space-y-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                Strategy Name
              </label>
              <.input
                field={@strategy_form[:name]}
                type="text"
                placeholder="e.g., RSI Divergence"
                class="w-full"
              />
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                Description
              </label>
              <.input
                field={@strategy_form[:description]}
                type="textarea"
                placeholder="Describe how this strategy works..."
                class="w-full"
              />
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                Strategy Type
              </label>
              <.input
                field={@strategy_form[:type]}
                type="select"
                options={[
                  {"Momentum", "momentum"},
                  {"Mean Reversion", "mean_reversion"},
                  {"Trend Following", "trend"},
                  {"Support/Resistance", "support_resistance"},
                  {"Gap Trading", "gap"}
                ]}
                class="w-full"
              />
            </div>
            <div class="flex justify-end gap-3">
              <button
                type="button"
                phx-click="toggle_form"
                class="px-4 py-2 bg-gray-200 dark:bg-gray-700 hover:bg-gray-300 dark:hover:bg-gray-600 text-gray-900 dark:text-gray-100 font-medium rounded-lg transition-colors"
              >
                Cancel
              </button>
              <button
                type="submit"
                class="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors"
              >
                Create Strategy
              </button>
            </div>
          </.form>
        </div>

        <%!-- Filters --%>
        <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-4">
          <div class="flex items-center gap-2">
            <span class="text-sm font-medium text-gray-700 dark:text-gray-300">Filter:</span>
            <button
              phx-click="filter_strategies"
              phx-value-filter="all"
              class={[
                "px-3 py-1 text-sm font-medium rounded transition-colors",
                @filter == :all && "bg-blue-600 text-white",
                @filter != :all && "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
              ]}
            >
              All
            </button>
            <button
              phx-click="filter_strategies"
              phx-value-filter="active"
              class={[
                "px-3 py-1 text-sm font-medium rounded transition-colors",
                @filter == :active && "bg-green-600 text-white",
                @filter != :active && "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
              ]}
            >
              Active
            </button>
            <button
              phx-click="filter_strategies"
              phx-value-filter="inactive"
              class={[
                "px-3 py-1 text-sm font-medium rounded transition-colors",
                @filter == :inactive && "bg-gray-600 text-white",
                @filter != :inactive &&
                  "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
              ]}
            >
              Inactive
            </button>
          </div>
        </div>

        <%!-- Strategies List --%>
        <div id="strategies" phx-update="stream" class="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <div id="strategies-empty-state" class="hidden only:block lg:col-span-2">
            <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-12 text-center">
              <.icon name="hero-light-bulb" class="w-12 h-12 mx-auto text-gray-400 mb-4" />
              <h3 class="text-lg font-medium text-gray-900 dark:text-gray-100 mb-2">
                No strategies created yet
              </h3>
              <p class="text-gray-500 dark:text-gray-400 mb-4">
                Create your first trading strategy to start generating signals
              </p>
              <button
                phx-click="toggle_form"
                class="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors"
              >
                Create First Strategy
              </button>
            </div>
          </div>

          <div
            :for={{dom_id, strategy} <- @streams.strategies}
            :if={@filter == :all or strategy.status == @filter}
            id={dom_id}
            class="bg-white dark:bg-gray-800 rounded-lg shadow hover:shadow-lg transition-shadow"
          >
            <div class="p-6">
              <div class="flex items-start justify-between mb-4">
                <div class="flex-1">
                  <div class="flex items-center gap-3 mb-2">
                    <h3 class="text-xl font-semibold text-gray-900 dark:text-gray-100">
                      {strategy.name}
                    </h3>
                    <span class={[
                      "px-2 py-1 text-xs font-medium rounded",
                      strategy.status == :active &&
                        "bg-green-100 dark:bg-green-900 text-green-800 dark:text-green-200",
                      strategy.status == :inactive &&
                        "bg-gray-100 dark:bg-gray-700 text-gray-800 dark:text-gray-200"
                    ]}>
                      {strategy.status |> to_string() |> String.capitalize()}
                    </span>
                  </div>
                  <p class="text-sm text-gray-600 dark:text-gray-400 mb-3">
                    {strategy.description}
                  </p>
                  <div class="text-xs text-gray-500 dark:text-gray-400">
                    Type:
                    <span class="font-medium">
                      {strategy.type |> to_string() |> String.replace("_", " ") |> String.capitalize()}
                    </span>
                  </div>
                </div>
              </div>

              <%!-- Performance Metrics --%>
              <div class="border-t border-gray-200 dark:border-gray-700 pt-4 mb-4">
                <div class="text-xs font-medium text-gray-500 dark:text-gray-400 mb-3">
                  Performance Metrics
                </div>
                <div class="grid grid-cols-2 gap-3">
                  <div>
                    <div class="text-xs text-gray-500 dark:text-gray-400">Win Rate</div>
                    <div class="text-lg font-semibold text-gray-900 dark:text-gray-100">
                      {strategy.performance.win_rate}%
                    </div>
                  </div>
                  <div>
                    <div class="text-xs text-gray-500 dark:text-gray-400">Total Signals</div>
                    <div class="text-lg font-semibold text-gray-900 dark:text-gray-100">
                      {strategy.performance.total_signals}
                    </div>
                  </div>
                  <div>
                    <div class="text-xs text-gray-500 dark:text-gray-400">Profit Factor</div>
                    <div class="text-lg font-semibold text-gray-900 dark:text-gray-100">
                      {strategy.performance.profit_factor}
                    </div>
                  </div>
                  <div>
                    <div class="text-xs text-gray-500 dark:text-gray-400">Avg Gain/Loss</div>
                    <div class="text-sm font-semibold">
                      <span class="text-green-600 dark:text-green-400">
                        +{strategy.performance.avg_gain}%
                      </span>
                      <span class="text-gray-400 mx-1">/</span>
                      <span class="text-red-600 dark:text-red-400">
                        {strategy.performance.avg_loss}%
                      </span>
                    </div>
                  </div>
                </div>
              </div>

              <%!-- Parameters --%>
              <div class="border-t border-gray-200 dark:border-gray-700 pt-4 mb-4">
                <div class="text-xs font-medium text-gray-500 dark:text-gray-400 mb-3">
                  Parameters
                </div>
                <div class="space-y-2">
                  <div :for={{key, value} <- strategy.parameters} class="flex justify-between text-sm">
                    <span class="text-gray-600 dark:text-gray-400">
                      {key |> to_string() |> String.replace("_", " ") |> String.capitalize()}:
                    </span>
                    <span class="font-medium text-gray-900 dark:text-gray-100">{value}</span>
                  </div>
                </div>
              </div>

              <%!-- Last Signal --%>
              <div :if={strategy.last_signal} class="text-xs text-gray-500 dark:text-gray-400 mb-4">
                Last signal: {Calendar.strftime(strategy.last_signal, "%b %d at %I:%M %p")}
              </div>

              <%!-- Actions --%>
              <div class="flex items-center gap-3">
                <button
                  phx-click="toggle_status"
                  phx-value-strategy_id={strategy.id}
                  class={[
                    "flex-1 px-4 py-2 font-medium rounded-lg transition-colors",
                    strategy.status == :active &&
                      "bg-yellow-100 dark:bg-yellow-900 hover:bg-yellow-200 dark:hover:bg-yellow-800 text-yellow-800 dark:text-yellow-200",
                    strategy.status == :inactive &&
                      "bg-green-100 dark:bg-green-900 hover:bg-green-200 dark:hover:bg-green-800 text-green-800 dark:text-green-200"
                  ]}
                >
                  {if strategy.status == :active, do: "Deactivate", else: "Activate"}
                </button>
                <button
                  phx-click="delete_strategy"
                  phx-value-strategy_id={strategy.id}
                  class="px-4 py-2 text-gray-400 hover:text-red-600 dark:hover:text-red-400 transition-colors"
                  title="Delete strategy"
                >
                  <.icon name="hero-trash" class="w-5 h-5" />
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
