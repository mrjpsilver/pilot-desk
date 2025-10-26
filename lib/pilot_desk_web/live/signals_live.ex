defmodule PilotDeskWeb.SignalsLive do
  use PilotDeskWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      :timer.send_interval(5000, self(), :update_signals)
    end

    signals = mock_signals()
    alerts = mock_alerts()

    {:ok,
     socket
     |> assign(:page_title, "Signals & Alerts")
     |> assign(:current_mode, :sandbox)
     |> assign(:current_page, :signals)
     |> assign(:filter, :all)
     |> assign(
       :alert_form,
       to_form(%{"symbol" => "", "condition" => "above", "price" => ""}, as: :alert)
     )
     |> assign(:signals_map, Map.new(signals, fn signal -> {signal.id, signal} end))
     |> assign(:alerts_map, Map.new(alerts, fn alert -> {alert.id, alert} end))
     |> assign(:signal_count, length(signals))
     |> assign(:alert_count, length(alerts))
     |> stream(:signals, signals)
     |> stream(:alerts, alerts)}
  end

  defp mock_signals do
    [
      %{
        id: "sig_1",
        symbol: "AAPL",
        type: :long,
        strategy: "Momentum Breakout",
        confidence: 85,
        entry_price: 178.50,
        target_price: 185.00,
        stop_loss: 175.00,
        risk_reward_ratio: 2.6,
        status: :active,
        generated_at: ~U[2025-01-26 09:15:00Z],
        reason: "Strong bullish momentum with volume surge above resistance"
      },
      %{
        id: "sig_2",
        symbol: "TSLA",
        type: :short,
        strategy: "Mean Reversion",
        confidence: 72,
        entry_price: 195.00,
        target_price: 188.00,
        stop_loss: 198.50,
        risk_reward_ratio: 2.0,
        status: :pending,
        generated_at: ~U[2025-01-26 09:00:00Z],
        reason: "Overbought RSI with bearish divergence"
      },
      %{
        id: "sig_3",
        symbol: "NVDA",
        type: :long,
        strategy: "Trend Following",
        confidence: 78,
        entry_price: 875.00,
        target_price: 900.00,
        stop_loss: 865.00,
        risk_reward_ratio: 2.5,
        status: :executed,
        generated_at: ~U[2025-01-26 08:30:00Z],
        reason: "Continuation pattern with strong volume"
      },
      %{
        id: "sig_4",
        symbol: "SPY",
        type: :long,
        strategy: "Support Bounce",
        confidence: 68,
        entry_price: 482.00,
        target_price: 488.00,
        stop_loss: 479.50,
        risk_reward_ratio: 2.4,
        status: :cancelled,
        generated_at: ~U[2025-01-26 08:00:00Z],
        reason: "Price reached key support level with positive sentiment"
      }
    ]
  end

  defp mock_alerts do
    [
      %{
        id: "alert_1",
        symbol: "AAPL",
        condition: "above",
        price: 180.00,
        current_price: 178.52,
        status: :active,
        created_at: ~U[2025-01-25 14:30:00Z]
      },
      %{
        id: "alert_2",
        symbol: "MSFT",
        condition: "below",
        price: 410.00,
        current_price: 412.75,
        status: :active,
        created_at: ~U[2025-01-25 10:00:00Z]
      },
      %{
        id: "alert_3",
        symbol: "TSLA",
        condition: "above",
        price: 200.00,
        current_price: 195.24,
        status: :triggered,
        created_at: ~U[2025-01-24 16:00:00Z],
        triggered_at: ~U[2025-01-25 11:30:00Z]
      }
    ]
  end

  @impl true
  def handle_info(:update_signals, socket) do
    # Simulate signal updates
    updated_signals =
      socket.assigns.signals_map
      |> Map.values()
      |> Enum.map(fn signal ->
        # Randomly update confidence
        if signal.status == :active and :rand.uniform() > 0.7 do
          %{signal | confidence: min(95, signal.confidence + :rand.uniform(3))}
        else
          signal
        end
      end)

    {:noreply,
     socket
     |> assign(:signals_map, Map.new(updated_signals, fn signal -> {signal.id, signal} end))
     |> stream(:signals, updated_signals, reset: true)}
  end

  @impl true
  def handle_event("filter_signals", %{"filter" => filter}, socket) do
    filter_atom = String.to_existing_atom(filter)
    {:noreply, assign(socket, :filter, filter_atom)}
  end

  @impl true
  def handle_event("execute_signal", %{"signal_id" => signal_id}, socket) do
    case Map.get(socket.assigns.signals_map, signal_id) do
      nil ->
        {:noreply, socket}

      signal ->
        updated_signal = %{signal | status: :executed}

        {:noreply,
         socket
         |> assign(:signals_map, Map.put(socket.assigns.signals_map, signal_id, updated_signal))
         |> stream_insert(:signals, updated_signal)
         |> put_flash(:info, "Signal executed for #{signal.symbol}")}
    end
  end

  @impl true
  def handle_event("dismiss_signal", %{"signal_id" => signal_id}, socket) do
    case Map.get(socket.assigns.signals_map, signal_id) do
      nil ->
        {:noreply, socket}

      signal ->
        updated_signal = %{signal | status: :cancelled}

        {:noreply,
         socket
         |> assign(:signals_map, Map.put(socket.assigns.signals_map, signal_id, updated_signal))
         |> stream_insert(:signals, updated_signal)
         |> put_flash(:info, "Signal dismissed for #{signal.symbol}")}
    end
  end

  @impl true
  def handle_event("create_alert", %{"alert" => alert_params}, socket) do
    symbol = alert_params["symbol"]
    condition = alert_params["condition"]
    price = alert_params["price"]

    if symbol != "" and price != "" do
      new_alert = %{
        id: "alert_#{System.unique_integer([:positive])}",
        symbol: symbol,
        condition: condition,
        price: String.to_float(price),
        current_price: :rand.uniform(500) + 50.0,
        status: :active,
        created_at: DateTime.utc_now()
      }

      {:noreply,
       socket
       |> assign(:alerts_map, Map.put(socket.assigns.alerts_map, new_alert.id, new_alert))
       |> assign(:alert_count, socket.assigns.alert_count + 1)
       |> stream_insert(:alerts, new_alert, at: 0)
       |> assign(
         :alert_form,
         to_form(%{"symbol" => "", "condition" => "above", "price" => ""}, as: :alert)
       )
       |> put_flash(:info, "Alert created for #{symbol}")}
    else
      {:noreply, put_flash(socket, :error, "Please fill in all fields")}
    end
  end

  @impl true
  def handle_event("delete_alert", %{"alert_id" => alert_id}, socket) do
    case Map.get(socket.assigns.alerts_map, alert_id) do
      nil ->
        {:noreply, socket}

      alert ->
        {:noreply,
         socket
         |> assign(:alerts_map, Map.delete(socket.assigns.alerts_map, alert_id))
         |> assign(:alert_count, socket.assigns.alert_count - 1)
         |> stream_delete(:alerts, alert)
         |> put_flash(:info, "Alert deleted for #{alert.symbol}")}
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
          <h1 class="text-3xl font-bold text-gray-900 dark:text-gray-100">
            Signals & Alerts
          </h1>
          <div class="text-sm text-gray-500 dark:text-gray-400">
            {@signal_count} active signals · {@alert_count} alerts
          </div>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
          <%!-- Signals Feed --%>
          <div class="lg:col-span-2 space-y-4">
            <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-4">
              <div class="flex items-center justify-between mb-4">
                <h2 class="text-xl font-semibold text-gray-900 dark:text-gray-100">
                  Trading Signals
                </h2>
                <div class="flex gap-2">
                  <button
                    phx-click="filter_signals"
                    phx-value-filter="all"
                    class={[
                      "px-3 py-1 text-sm font-medium rounded transition-colors",
                      @filter == :all && "bg-blue-600 text-white",
                      @filter != :all &&
                        "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
                    ]}
                  >
                    All
                  </button>
                  <button
                    phx-click="filter_signals"
                    phx-value-filter="active"
                    class={[
                      "px-3 py-1 text-sm font-medium rounded transition-colors",
                      @filter == :active && "bg-blue-600 text-white",
                      @filter != :active &&
                        "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
                    ]}
                  >
                    Active
                  </button>
                  <button
                    phx-click="filter_signals"
                    phx-value-filter="pending"
                    class={[
                      "px-3 py-1 text-sm font-medium rounded transition-colors",
                      @filter == :pending && "bg-blue-600 text-white",
                      @filter != :pending &&
                        "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
                    ]}
                  >
                    Pending
                  </button>
                </div>
              </div>

              <div id="signals" phx-update="stream" class="space-y-4">
                <div id="signals-empty-state" class="hidden only:block text-center py-12">
                  <.icon name="hero-signal" class="w-12 h-12 mx-auto text-gray-400 mb-4" />
                  <h3 class="text-lg font-medium text-gray-900 dark:text-gray-100 mb-2">
                    No signals available
                  </h3>
                  <p class="text-gray-500 dark:text-gray-400">
                    Trading signals will appear here when generated
                  </p>
                </div>

                <div
                  :for={{dom_id, signal} <- @streams.signals}
                  :if={@filter == :all or signal.status == @filter}
                  id={dom_id}
                  class="border border-gray-200 dark:border-gray-700 rounded-lg p-4 hover:shadow-md transition-shadow"
                >
                  <div class="flex items-start justify-between mb-3">
                    <div class="flex items-center gap-3">
                      <div class="text-2xl font-bold text-gray-900 dark:text-gray-100">
                        {signal.symbol}
                      </div>
                      <span class={[
                        "px-2 py-1 text-xs font-semibold rounded-full",
                        signal.type == :long &&
                          "bg-green-100 dark:bg-green-900 text-green-800 dark:text-green-200",
                        signal.type == :short &&
                          "bg-red-100 dark:bg-red-900 text-red-800 dark:text-red-200"
                      ]}>
                        {signal.type |> to_string() |> String.upcase()}
                      </span>
                      <span class={[
                        "px-2 py-1 text-xs font-medium rounded",
                        signal.status == :active &&
                          "bg-blue-100 dark:bg-blue-900 text-blue-800 dark:text-blue-200",
                        signal.status == :pending &&
                          "bg-yellow-100 dark:bg-yellow-900 text-yellow-800 dark:text-yellow-200",
                        signal.status == :executed &&
                          "bg-green-100 dark:bg-green-900 text-green-800 dark:text-green-200",
                        signal.status == :cancelled &&
                          "bg-gray-100 dark:bg-gray-700 text-gray-800 dark:text-gray-200"
                      ]}>
                        {signal.status |> to_string() |> String.capitalize()}
                      </span>
                    </div>
                    <div class="flex items-center gap-2">
                      <div class="text-right">
                        <div class="text-xs text-gray-500 dark:text-gray-400">Confidence</div>
                        <div class="text-lg font-bold text-gray-900 dark:text-gray-100">
                          {signal.confidence}%
                        </div>
                      </div>
                    </div>
                  </div>

                  <div class="text-sm text-gray-600 dark:text-gray-400 mb-3">
                    <span class="font-medium">Strategy:</span> {signal.strategy}
                  </div>

                  <div class="grid grid-cols-3 gap-3 mb-3">
                    <div>
                      <div class="text-xs text-gray-500 dark:text-gray-400">Entry</div>
                      <div class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                        ${signal.entry_price}
                      </div>
                    </div>
                    <div>
                      <div class="text-xs text-gray-500 dark:text-gray-400">Target</div>
                      <div class="text-sm font-semibold text-green-600 dark:text-green-400">
                        ${signal.target_price}
                      </div>
                    </div>
                    <div>
                      <div class="text-xs text-gray-500 dark:text-gray-400">Stop Loss</div>
                      <div class="text-sm font-semibold text-red-600 dark:text-red-400">
                        ${signal.stop_loss}
                      </div>
                    </div>
                  </div>

                  <div class="mb-3">
                    <div class="text-xs text-gray-500 dark:text-gray-400 mb-1">
                      Risk/Reward: {signal.risk_reward_ratio}:1
                    </div>
                    <div class="text-sm text-gray-700 dark:text-gray-300">
                      {signal.reason}
                    </div>
                  </div>

                  <div class="flex items-center justify-between">
                    <div class="text-xs text-gray-500 dark:text-gray-400">
                      Generated {Calendar.strftime(signal.generated_at, "%b %d at %I:%M %p")}
                    </div>
                    <div :if={signal.status in [:active, :pending]} class="flex gap-2">
                      <button
                        phx-click="execute_signal"
                        phx-value-signal_id={signal.id}
                        class="px-3 py-1 bg-green-600 hover:bg-green-700 text-white text-sm font-medium rounded transition-colors"
                      >
                        Execute
                      </button>
                      <button
                        phx-click="dismiss_signal"
                        phx-value-signal_id={signal.id}
                        class="px-3 py-1 bg-gray-300 dark:bg-gray-600 hover:bg-gray-400 dark:hover:bg-gray-500 text-gray-800 dark:text-gray-200 text-sm font-medium rounded transition-colors"
                      >
                        Dismiss
                      </button>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <%!-- Alerts Section --%>
          <div class="space-y-4">
            <%!-- Create Alert Form --%>
            <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-4">
              <h2 class="text-lg font-semibold text-gray-900 dark:text-gray-100 mb-4">
                Create Price Alert
              </h2>
              <.form for={@alert_form} phx-submit="create_alert" class="space-y-3">
                <div>
                  <.input
                    field={@alert_form[:symbol]}
                    type="text"
                    placeholder="Symbol (e.g., AAPL)"
                    class="w-full"
                  />
                </div>
                <div>
                  <.input
                    field={@alert_form[:condition]}
                    type="select"
                    options={[{"Price goes above", "above"}, {"Price goes below", "below"}]}
                    class="w-full"
                  />
                </div>
                <div>
                  <.input
                    field={@alert_form[:price]}
                    type="text"
                    placeholder="Price"
                    class="w-full"
                  />
                </div>
                <button
                  type="submit"
                  class="w-full px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors"
                >
                  Create Alert
                </button>
              </.form>
            </div>

            <%!-- Active Alerts --%>
            <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-4">
              <h2 class="text-lg font-semibold text-gray-900 dark:text-gray-100 mb-4">
                Active Alerts
              </h2>
              <div id="alerts" phx-update="stream" class="space-y-3">
                <div id="alerts-empty-state" class="hidden only:block text-center py-6">
                  <.icon name="hero-bell-slash" class="w-8 h-8 mx-auto text-gray-400 mb-2" />
                  <p class="text-sm text-gray-500 dark:text-gray-400">
                    No alerts set
                  </p>
                </div>

                <div
                  :for={{dom_id, alert} <- @streams.alerts}
                  id={dom_id}
                  class={[
                    "border rounded-lg p-3",
                    alert.status == :active && "border-gray-200 dark:border-gray-700",
                    alert.status == :triggered &&
                      "border-green-500 dark:border-green-600 bg-green-50 dark:bg-green-900/20"
                  ]}
                >
                  <div class="flex items-start justify-between mb-2">
                    <div>
                      <div class="font-semibold text-gray-900 dark:text-gray-100">
                        {alert.symbol}
                      </div>
                      <div class="text-xs text-gray-500 dark:text-gray-400">
                        {if alert.condition == "above", do: "Above", else: "Below"} ${alert.price}
                      </div>
                    </div>
                    <button
                      :if={alert.status == :active}
                      phx-click="delete_alert"
                      phx-value-alert_id={alert.id}
                      class="text-gray-400 hover:text-red-600 dark:hover:text-red-400"
                    >
                      <.icon name="hero-x-mark" class="w-4 h-4" />
                    </button>
                  </div>
                  <div class="text-xs text-gray-600 dark:text-gray-400">
                    Current: ${alert.current_price}
                  </div>
                  <div
                    :if={alert.status == :triggered}
                    class="mt-2 text-xs font-medium text-green-700 dark:text-green-300"
                  >
                    Triggered {Calendar.strftime(alert.triggered_at, "%b %d at %I:%M %p")}
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
