defmodule PilotDeskWeb.DashboardLive do
  use PilotDeskWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Dashboard")
     |> assign(:current_mode, :sandbox)
     |> assign(:current_page, :dashboard)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_mode={@current_mode} current_page={@current_page}>
      <div class="space-y-6">
        <div class="flex items-center justify-between">
          <h1 class="text-3xl font-bold text-gray-900 dark:text-gray-100">
            Dashboard
          </h1>
          <div class="text-sm text-gray-500">
            Welcome to PilotDesk
          </div>
        </div>

        <%!-- Placeholder content - will be replaced with actual dashboard widgets --%>
        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <h3 class="text-lg font-semibold mb-2 text-gray-900 dark:text-gray-100">
              Portfolio Summary
            </h3>
            <p class="text-gray-600 dark:text-gray-400">Coming soon...</p>
          </div>

          <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <h3 class="text-lg font-semibold mb-2 text-gray-900 dark:text-gray-100">
              Recent Trades
            </h3>
            <p class="text-gray-600 dark:text-gray-400">Coming soon...</p>
          </div>

          <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <h3 class="text-lg font-semibold mb-2 text-gray-900 dark:text-gray-100">
              Active Signals
            </h3>
            <p class="text-gray-600 dark:text-gray-400">Coming soon...</p>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def handle_event("change_mode", %{"mode" => mode}, socket) do
    mode_atom = String.to_existing_atom(mode)
    {:noreply, assign(socket, :current_mode, mode_atom)}
  end
end
