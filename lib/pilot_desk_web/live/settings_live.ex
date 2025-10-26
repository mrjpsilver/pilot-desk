defmodule PilotDeskWeb.SettingsLive do
  use PilotDeskWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Settings")
     |> assign(:current_mode, :sandbox)
     |> assign(:current_page, :settings)
     |> assign(:active_section, :preferences)
     |> assign(:settings, load_mock_settings())
     |> assign(:preferences_form, to_form(mock_preferences_form(), as: :preferences))
     |> assign(:trading_form, to_form(mock_trading_form(), as: :trading))
     |> assign(:risk_form, to_form(mock_risk_form(), as: :risk))
     |> assign(:api_form, to_form(mock_api_form(), as: :api))}
  end

  defp load_mock_settings do
    %{
      preferences: %{
        notifications_enabled: true,
        email_alerts: true,
        sound_enabled: false,
        auto_execute_signals: false
      },
      trading: %{
        default_position_size: 100,
        max_open_positions: 5,
        default_order_type: "market",
        time_in_force: "day"
      },
      risk: %{
        max_risk_per_trade: 2.0,
        max_daily_loss: 500.0,
        position_size_method: "fixed",
        require_stop_loss: true
      },
      api: %{
        alpaca_api_key: "PKXXXXXXXXXX",
        alpaca_secret_key: "••••••••••••••••",
        paper_trading: true,
        api_connected: true
      }
    }
  end

  defp mock_preferences_form do
    %{
      "notifications_enabled" => "true",
      "email_alerts" => "true",
      "sound_enabled" => "false",
      "auto_execute_signals" => "false"
    }
  end

  defp mock_trading_form do
    %{
      "default_position_size" => "100",
      "max_open_positions" => "5",
      "default_order_type" => "market",
      "time_in_force" => "day"
    }
  end

  defp mock_risk_form do
    %{
      "max_risk_per_trade" => "2.0",
      "max_daily_loss" => "500.0",
      "position_size_method" => "fixed",
      "require_stop_loss" => "true"
    }
  end

  defp mock_api_form do
    %{
      "alpaca_api_key" => "PKXXXXXXXXXX",
      "alpaca_secret_key" => "",
      "paper_trading" => "true"
    }
  end

  @impl true
  def handle_event("change_section", %{"section" => section}, socket) do
    section_atom = String.to_existing_atom(section)
    {:noreply, assign(socket, :active_section, section_atom)}
  end

  @impl true
  def handle_event("save_preferences", %{"preferences" => _preferences}, socket) do
    # In real app, would save to database
    {:noreply, put_flash(socket, :info, "Preferences saved successfully")}
  end

  @impl true
  def handle_event("save_trading", %{"trading" => _trading}, socket) do
    # In real app, would save to database
    {:noreply, put_flash(socket, :info, "Trading settings saved successfully")}
  end

  @impl true
  def handle_event("save_risk", %{"risk" => _risk}, socket) do
    # In real app, would save to database
    {:noreply, put_flash(socket, :info, "Risk management settings saved successfully")}
  end

  @impl true
  def handle_event("save_api", %{"api" => _api}, socket) do
    # In real app, would validate and save API credentials
    {:noreply, put_flash(socket, :info, "API configuration saved successfully")}
  end

  @impl true
  def handle_event("test_api_connection", _params, socket) do
    # In real app, would test connection to Alpaca API
    {:noreply, put_flash(socket, :info, "API connection successful")}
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
        <div>
          <h1 class="text-3xl font-bold text-gray-900 dark:text-gray-100">
            Settings
          </h1>
          <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">
            Configure your trading preferences and system settings
          </p>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-4 gap-6">
          <%!-- Sidebar Navigation --%>
          <div class="lg:col-span-1">
            <nav class="bg-white dark:bg-gray-800 rounded-lg shadow p-4 space-y-1">
              <button
                phx-click="change_section"
                phx-value-section="preferences"
                class={[
                  "w-full text-left px-4 py-2 rounded-lg transition-colors",
                  @active_section == :preferences && "bg-blue-600 text-white",
                  @active_section != :preferences &&
                    "text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700"
                ]}
              >
                <div class="flex items-center gap-3">
                  <.icon name="hero-user-circle" class="w-5 h-5" />
                  <span class="font-medium">Preferences</span>
                </div>
              </button>
              <button
                phx-click="change_section"
                phx-value-section="trading"
                class={[
                  "w-full text-left px-4 py-2 rounded-lg transition-colors",
                  @active_section == :trading && "bg-blue-600 text-white",
                  @active_section != :trading &&
                    "text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700"
                ]}
              >
                <div class="flex items-center gap-3">
                  <.icon name="hero-chart-bar" class="w-5 h-5" />
                  <span class="font-medium">Trading</span>
                </div>
              </button>
              <button
                phx-click="change_section"
                phx-value-section="risk"
                class={[
                  "w-full text-left px-4 py-2 rounded-lg transition-colors",
                  @active_section == :risk && "bg-blue-600 text-white",
                  @active_section != :risk &&
                    "text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700"
                ]}
              >
                <div class="flex items-center gap-3">
                  <.icon name="hero-shield-check" class="w-5 h-5" />
                  <span class="font-medium">Risk Management</span>
                </div>
              </button>
              <button
                phx-click="change_section"
                phx-value-section="api"
                class={[
                  "w-full text-left px-4 py-2 rounded-lg transition-colors",
                  @active_section == :api && "bg-blue-600 text-white",
                  @active_section != :api &&
                    "text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700"
                ]}
              >
                <div class="flex items-center gap-3">
                  <.icon name="hero-key" class="w-5 h-5" />
                  <span class="font-medium">API Configuration</span>
                </div>
              </button>
            </nav>
          </div>

          <%!-- Settings Content --%>
          <div class="lg:col-span-3">
            <%!-- Preferences Section --%>
            <div
              :if={@active_section == :preferences}
              class="bg-white dark:bg-gray-800 rounded-lg shadow p-6"
            >
              <h2 class="text-2xl font-semibold text-gray-900 dark:text-gray-100 mb-6">
                User Preferences
              </h2>
              <.form for={@preferences_form} phx-submit="save_preferences" class="space-y-6">
                <div>
                  <h3 class="text-lg font-medium text-gray-900 dark:text-gray-100 mb-4">
                    Notifications
                  </h3>
                  <div class="space-y-4">
                    <label class="flex items-center gap-3">
                      <.input
                        field={@preferences_form[:notifications_enabled]}
                        type="checkbox"
                        class="w-4 h-4"
                      />
                      <div>
                        <div class="font-medium text-gray-900 dark:text-gray-100">
                          Enable Notifications
                        </div>
                        <div class="text-sm text-gray-500 dark:text-gray-400">
                          Receive notifications for important events
                        </div>
                      </div>
                    </label>
                    <label class="flex items-center gap-3">
                      <.input
                        field={@preferences_form[:email_alerts]}
                        type="checkbox"
                        class="w-4 h-4"
                      />
                      <div>
                        <div class="font-medium text-gray-900 dark:text-gray-100">Email Alerts</div>
                        <div class="text-sm text-gray-500 dark:text-gray-400">
                          Send email alerts for signals and trades
                        </div>
                      </div>
                    </label>
                    <label class="flex items-center gap-3">
                      <.input
                        field={@preferences_form[:sound_enabled]}
                        type="checkbox"
                        class="w-4 h-4"
                      />
                      <div>
                        <div class="font-medium text-gray-900 dark:text-gray-100">
                          Sound Notifications
                        </div>
                        <div class="text-sm text-gray-500 dark:text-gray-400">
                          Play sound when new signals arrive
                        </div>
                      </div>
                    </label>
                  </div>
                </div>

                <div class="border-t border-gray-200 dark:border-gray-700 pt-6">
                  <h3 class="text-lg font-medium text-gray-900 dark:text-gray-100 mb-4">
                    Automation
                  </h3>
                  <label class="flex items-center gap-3">
                    <.input
                      field={@preferences_form[:auto_execute_signals]}
                      type="checkbox"
                      class="w-4 h-4"
                    />
                    <div>
                      <div class="font-medium text-gray-900 dark:text-gray-100">
                        Auto-Execute Signals
                      </div>
                      <div class="text-sm text-gray-500 dark:text-gray-400">
                        Automatically execute high-confidence signals (Simulation/Live mode only)
                      </div>
                    </div>
                  </label>
                </div>

                <div class="flex justify-end">
                  <button
                    type="submit"
                    class="px-6 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors"
                  >
                    Save Preferences
                  </button>
                </div>
              </.form>
            </div>

            <%!-- Trading Section --%>
            <div
              :if={@active_section == :trading}
              class="bg-white dark:bg-gray-800 rounded-lg shadow p-6"
            >
              <h2 class="text-2xl font-semibold text-gray-900 dark:text-gray-100 mb-6">
                Trading Configuration
              </h2>
              <.form for={@trading_form} phx-submit="save_trading" class="space-y-6">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Default Position Size (shares)
                    </label>
                    <.input
                      field={@trading_form[:default_position_size]}
                      type="number"
                      class="w-full"
                    />
                    <p class="text-xs text-gray-500 dark:text-gray-400 mt-1">
                      Default number of shares per position
                    </p>
                  </div>
                  <div>
                    <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Max Open Positions
                    </label>
                    <.input
                      field={@trading_form[:max_open_positions]}
                      type="number"
                      class="w-full"
                    />
                    <p class="text-xs text-gray-500 dark:text-gray-400 mt-1">
                      Maximum number of concurrent positions
                    </p>
                  </div>
                  <div>
                    <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Default Order Type
                    </label>
                    <.input
                      field={@trading_form[:default_order_type]}
                      type="select"
                      options={[
                        {"Market", "market"},
                        {"Limit", "limit"},
                        {"Stop", "stop"},
                        {"Stop Limit", "stop_limit"}
                      ]}
                      class="w-full"
                    />
                  </div>
                  <div>
                    <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Time in Force
                    </label>
                    <.input
                      field={@trading_form[:time_in_force]}
                      type="select"
                      options={[
                        {"Day", "day"},
                        {"GTC (Good Till Cancel)", "gtc"},
                        {"IOC (Immediate or Cancel)", "ioc"}
                      ]}
                      class="w-full"
                    />
                  </div>
                </div>

                <div class="flex justify-end">
                  <button
                    type="submit"
                    class="px-6 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors"
                  >
                    Save Trading Settings
                  </button>
                </div>
              </.form>
            </div>

            <%!-- Risk Management Section --%>
            <div
              :if={@active_section == :risk}
              class="bg-white dark:bg-gray-800 rounded-lg shadow p-6"
            >
              <h2 class="text-2xl font-semibold text-gray-900 dark:text-gray-100 mb-6">
                Risk Management
              </h2>
              <.form for={@risk_form} phx-submit="save_risk" class="space-y-6">
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Max Risk Per Trade (%)
                    </label>
                    <.input
                      field={@risk_form[:max_risk_per_trade]}
                      type="number"
                      step="0.1"
                      class="w-full"
                    />
                    <p class="text-xs text-gray-500 dark:text-gray-400 mt-1">
                      Maximum percentage of account to risk per trade
                    </p>
                  </div>
                  <div>
                    <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Max Daily Loss ($)
                    </label>
                    <.input
                      field={@risk_form[:max_daily_loss]}
                      type="number"
                      step="0.01"
                      class="w-full"
                    />
                    <p class="text-xs text-gray-500 dark:text-gray-400 mt-1">
                      Stop trading after this loss amount in one day
                    </p>
                  </div>
                  <div>
                    <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Position Size Method
                    </label>
                    <.input
                      field={@risk_form[:position_size_method]}
                      type="select"
                      options={[
                        {"Fixed", "fixed"},
                        {"Percent of Account", "percent"},
                        {"Risk-Based", "risk_based"}
                      ]}
                      class="w-full"
                    />
                  </div>
                </div>

                <div class="border-t border-gray-200 dark:border-gray-700 pt-6">
                  <label class="flex items-center gap-3">
                    <.input
                      field={@risk_form[:require_stop_loss]}
                      type="checkbox"
                      class="w-4 h-4"
                    />
                    <div>
                      <div class="font-medium text-gray-900 dark:text-gray-100">
                        Require Stop Loss
                      </div>
                      <div class="text-sm text-gray-500 dark:text-gray-400">
                        Prevent trades without stop loss orders
                      </div>
                    </div>
                  </label>
                </div>

                <div class="flex justify-end">
                  <button
                    type="submit"
                    class="px-6 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors"
                  >
                    Save Risk Settings
                  </button>
                </div>
              </.form>
            </div>

            <%!-- API Configuration Section --%>
            <div :if={@active_section == :api} class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <h2 class="text-2xl font-semibold text-gray-900 dark:text-gray-100 mb-6">
                API Configuration
              </h2>
              <.form for={@api_form} phx-submit="save_api" class="space-y-6">
                <div class="bg-blue-50 dark:bg-blue-900/20 border border-blue-200 dark:border-blue-800 rounded-lg p-4 mb-6">
                  <div class="flex items-start gap-3">
                    <.icon
                      name="hero-information-circle"
                      class="w-5 h-5 text-blue-600 dark:text-blue-400 mt-0.5"
                    />
                    <div class="text-sm text-blue-800 dark:text-blue-200">
                      <p class="font-medium mb-1">Alpaca API Integration</p>
                      <p>
                        Connect your Alpaca account for Simulation and Live trading modes.
                        Get your API keys from
                        <a href="https://alpaca.markets" target="_blank" class="underline">
                          alpaca.markets
                        </a>
                      </p>
                    </div>
                  </div>
                </div>

                <div class="space-y-4">
                  <div>
                    <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      API Key
                    </label>
                    <.input
                      field={@api_form[:alpaca_api_key]}
                      type="text"
                      placeholder="PKXXXXXXXXXX"
                      class="w-full font-mono text-sm"
                    />
                  </div>
                  <div>
                    <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                      Secret Key
                    </label>
                    <.input
                      field={@api_form[:alpaca_secret_key]}
                      type="password"
                      placeholder="Enter your secret key"
                      class="w-full font-mono text-sm"
                    />
                  </div>
                  <label class="flex items-center gap-3">
                    <.input
                      field={@api_form[:paper_trading]}
                      type="checkbox"
                      class="w-4 h-4"
                    />
                    <div>
                      <div class="font-medium text-gray-900 dark:text-gray-100">
                        Use Paper Trading
                      </div>
                      <div class="text-sm text-gray-500 dark:text-gray-400">
                        Connect to Alpaca paper trading environment (recommended for testing)
                      </div>
                    </div>
                  </label>
                </div>

                <div
                  :if={@settings.api.api_connected}
                  class="bg-green-50 dark:bg-green-900/20 border border-green-200 dark:border-green-800 rounded-lg p-4"
                >
                  <div class="flex items-center gap-3">
                    <.icon
                      name="hero-check-circle"
                      class="w-5 h-5 text-green-600 dark:text-green-400"
                    />
                    <div class="text-sm text-green-800 dark:text-green-200">
                      <span class="font-medium">API Connected</span>
                      - Your Alpaca account is connected and ready
                    </div>
                  </div>
                </div>

                <div class="flex justify-end gap-3">
                  <button
                    type="button"
                    phx-click="test_api_connection"
                    class="px-6 py-2 bg-gray-200 dark:bg-gray-700 hover:bg-gray-300 dark:hover:bg-gray-600 text-gray-900 dark:text-gray-100 font-medium rounded-lg transition-colors"
                  >
                    Test Connection
                  </button>
                  <button
                    type="submit"
                    class="px-6 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors"
                  >
                    Save API Configuration
                  </button>
                </div>
              </.form>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
