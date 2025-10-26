defmodule PilotDeskWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use PilotDeskWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  attr :current_mode, :atom, default: :sandbox, doc: "current trading mode"
  attr :current_page, :atom, default: :dashboard, doc: "current page"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-50 dark:bg-gray-900">
      <%!-- Top Navigation Bar --%>
      <header class="fixed top-0 left-0 right-0 h-16 bg-white dark:bg-gray-800 border-b border-gray-200 dark:border-gray-700 z-30">
        <div class="h-full px-4 flex items-center justify-between">
          <%!-- Logo --%>
          <div class="flex items-center gap-3">
            <.link navigate={~p"/"} class="flex items-center gap-2 group">
              <img
                src={~p"/images/logo.svg"}
                width="32"
                class="group-hover:scale-110 transition-transform"
              />
              <span class="text-xl font-bold text-gray-900 dark:text-gray-100">PilotDesk</span>
            </.link>
          </div>

          <%!-- Mode Switcher --%>
          <.mode_switcher current_mode={@current_mode} />

          <%!-- Right Side Actions --%>
          <div class="flex items-center gap-4">
            <.theme_toggle />
          </div>
        </div>
      </header>

      <%!-- Main Layout with Sidebar --%>
      <div class="flex pt-16">
        <%!-- Sidebar Navigation --%>
        <.sidebar current_page={@current_page} />

        <%!-- Main Content Area --%>
        <main class="flex-1 ml-64 p-8">
          <div class="max-w-7xl mx-auto">
            {render_slot(@inner_block)}
          </div>
        </main>
      </div>

      <.flash_group flash={@flash} />
    </div>
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={show(".phx-client-error #client-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={show(".phx-server-error #server-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="card relative flex flex-row items-center border-2 border-base-300 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border-1 border-base-200 bg-base-100 brightness-200 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 transition-[left]" />

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>
    </div>
    """
  end

  @doc """
  Renders the mode switcher for Sandbox/Simulation/Live modes.
  """
  attr :current_mode, :atom, required: true

  def mode_switcher(assigns) do
    ~H"""
    <div class="flex items-center gap-2">
      <span class="text-sm font-medium text-gray-600 dark:text-gray-400">Mode:</span>
      <div class="flex rounded-lg bg-gray-100 dark:bg-gray-700 p-1">
        <button
          phx-click="change_mode"
          phx-value-mode="sandbox"
          class={[
            "px-4 py-1.5 text-sm font-medium rounded-md transition-all",
            @current_mode == :sandbox &&
              "bg-green-500 text-white shadow-sm",
            @current_mode != :sandbox &&
              "text-gray-700 dark:text-gray-300 hover:text-gray-900 dark:hover:text-gray-100"
          ]}
        >
          🟢 Sandbox
        </button>

        <button
          phx-click="change_mode"
          phx-value-mode="simulation"
          class={[
            "px-4 py-1.5 text-sm font-medium rounded-md transition-all",
            @current_mode == :simulation &&
              "bg-blue-500 text-white shadow-sm",
            @current_mode != :simulation &&
              "text-gray-700 dark:text-gray-300 hover:text-gray-900 dark:hover:text-gray-100"
          ]}
        >
          🔵 Simulation
        </button>

        <button
          phx-click="change_mode"
          phx-value-mode="live"
          class={[
            "px-4 py-1.5 text-sm font-medium rounded-md transition-all",
            @current_mode == :live &&
              "bg-red-500 text-white shadow-sm",
            @current_mode != :live &&
              "text-gray-700 dark:text-gray-300 hover:text-gray-900 dark:hover:text-gray-100"
          ]}
        >
          🔴 Live
        </button>
      </div>
    </div>
    """
  end

  @doc """
  Renders the sidebar navigation.
  """
  attr :current_page, :atom, required: true

  def sidebar(assigns) do
    ~H"""
    <aside class="fixed left-0 top-16 h-[calc(100vh-4rem)] w-64 bg-white dark:bg-gray-800 border-r border-gray-200 dark:border-gray-700 overflow-y-auto">
      <nav class="p-4 space-y-1">
        <.nav_item
          icon="hero-home"
          label="Dashboard"
          path={~p"/"}
          active={@current_page == :dashboard}
        />

        <.nav_item
          icon="hero-eye"
          label="Watchlist"
          path={~p"/watchlist"}
          active={@current_page == :watchlist}
        />

        <.nav_item
          icon="hero-bell-alert"
          label="Signals"
          path={~p"/signals"}
          active={@current_page == :signals}
        />

        <.nav_item
          icon="hero-chart-bar"
          label="Positions"
          path={~p"/positions"}
          active={@current_page == :positions}
        />

        <.nav_item
          icon="hero-chart-bar-square"
          label="Charts"
          path={~p"/charts"}
          active={@current_page == :charts}
        />

        <.nav_item
          icon="hero-book-open"
          label="Journal"
          path={~p"/journal"}
          active={@current_page == :journal}
        />

        <.nav_item
          icon="hero-light-bulb"
          label="Strategies"
          path={~p"/strategies"}
          active={@current_page == :strategies}
        />

        <div class="pt-4 mt-4 border-t border-gray-200 dark:border-gray-700">
          <.nav_item
            icon="hero-cog-6-tooth"
            label="Settings"
            path={~p"/settings"}
            active={@current_page == :settings}
          />
        </div>
      </nav>
    </aside>
    """
  end

  @doc """
  Renders a navigation item.
  """
  attr :icon, :string, required: true
  attr :label, :string, required: true
  attr :path, :string, required: true
  attr :active, :boolean, default: false

  def nav_item(assigns) do
    ~H"""
    <.link
      navigate={@path}
      class={[
        "flex items-center gap-3 px-4 py-2.5 rounded-lg transition-all group",
        @active &&
          "bg-blue-50 dark:bg-blue-900/20 text-blue-600 dark:text-blue-400",
        !@active &&
          "text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700"
      ]}
    >
      <.icon
        name={@icon}
        class={
          if @active do
            "w-5 h-5 transition-transform group-hover:scale-110 text-blue-600 dark:text-blue-400"
          else
            "w-5 h-5 transition-transform group-hover:scale-110 text-gray-500 dark:text-gray-400"
          end
        }
      />
      <span class="font-medium">{@label}</span>
    </.link>
    """
  end
end
