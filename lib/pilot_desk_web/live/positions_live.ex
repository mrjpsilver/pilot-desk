defmodule PilotDeskWeb.PositionsLive do
  use PilotDeskWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      :timer.send_interval(2000, self(), :update_prices)
    end

    open_positions = mock_open_positions()
    closed_positions = mock_closed_positions()

    total_pl = Enum.reduce(open_positions, 0.0, fn pos, acc -> acc + pos.unrealized_pl end)
    total_pl_percent = if total_pl != 0, do: Float.round(total_pl / 50000 * 100, 2), else: 0.0

    {:ok,
     socket
     |> assign(:page_title, "Positions")
     |> assign(:current_mode, :sandbox)
     |> assign(:current_page, :positions)
     |> assign(:view, :open)
     |> assign(:open_positions_map, Map.new(open_positions, fn pos -> {pos.id, pos} end))
     |> assign(:closed_positions_map, Map.new(closed_positions, fn pos -> {pos.id, pos} end))
     |> assign(:open_count, length(open_positions))
     |> assign(:closed_count, length(closed_positions))
     |> assign(:total_pl, total_pl)
     |> assign(:total_pl_percent, total_pl_percent)
     |> stream(:open_positions, open_positions)
     |> stream(:closed_positions, closed_positions)}
  end

  defp mock_open_positions do
    [
      %{
        id: "pos_1",
        symbol: "AAPL",
        side: :long,
        quantity: 50,
        entry_price: 176.18,
        current_price: 178.52,
        unrealized_pl: 117.00,
        unrealized_pl_percent: 1.33,
        opened_at: ~U[2025-01-25 09:30:00Z],
        stop_loss: 174.00,
        take_profit: 182.00
      },
      %{
        id: "pos_2",
        symbol: "NVDA",
        side: :long,
        quantity: 20,
        entry_price: 863.44,
        current_price: 875.89,
        unrealized_pl: 249.00,
        unrealized_pl_percent: 1.44,
        opened_at: ~U[2025-01-24 10:15:00Z],
        stop_loss: 850.00,
        take_profit: 900.00
      },
      %{
        id: "pos_3",
        symbol: "TSLA",
        side: :short,
        quantity: 30,
        entry_price: 199.76,
        current_price: 195.24,
        unrealized_pl: 135.60,
        unrealized_pl_percent: 2.26,
        opened_at: ~U[2025-01-23 14:20:00Z],
        stop_loss: 205.00,
        take_profit: 188.00
      }
    ]
  end

  defp mock_closed_positions do
    [
      %{
        id: "pos_c1",
        symbol: "MSFT",
        side: :long,
        quantity: 25,
        entry_price: 415.96,
        exit_price: 412.75,
        realized_pl: -80.25,
        realized_pl_percent: -0.77,
        opened_at: ~U[2025-01-22 09:30:00Z],
        closed_at: ~U[2025-01-26 15:45:00Z],
        hold_time_hours: 102
      },
      %{
        id: "pos_c2",
        symbol: "GOOGL",
        side: :long,
        quantity: 40,
        entry_price: 143.76,
        exit_price: 145.63,
        realized_pl: 74.80,
        realized_pl_percent: 1.30,
        opened_at: ~U[2025-01-20 11:00:00Z],
        closed_at: ~U[2025-01-25 13:30:00Z],
        hold_time_hours: 122
      },
      %{
        id: "pos_c3",
        symbol: "SPY",
        side: :long,
        quantity: 100,
        entry_price: 481.36,
        exit_price: 482.31,
        realized_pl: 95.00,
        realized_pl_percent: 0.20,
        opened_at: ~U[2025-01-19 09:30:00Z],
        closed_at: ~U[2025-01-24 16:00:00Z],
        hold_time_hours: 126
      },
      %{
        id: "pos_c4",
        symbol: "AMD",
        side: :short,
        quantity: 60,
        entry_price: 152.30,
        exit_price: 148.15,
        realized_pl: 249.00,
        realized_pl_percent: 2.72,
        opened_at: ~U[2025-01-18 10:00:00Z],
        closed_at: ~U[2025-01-23 14:30:00Z],
        hold_time_hours: 124
      }
    ]
  end

  @impl true
  def handle_info(:update_prices, socket) do
    # Simulate price updates for open positions
    updated_positions =
      socket.assigns.open_positions_map
      |> Map.values()
      |> Enum.map(fn pos ->
        price_change = (:rand.uniform(200) - 100) / 100
        new_price = Float.round(pos.current_price + price_change, 2)

        unrealized_pl =
          if pos.side == :long do
            Float.round((new_price - pos.entry_price) * pos.quantity, 2)
          else
            Float.round((pos.entry_price - new_price) * pos.quantity, 2)
          end

        unrealized_pl_percent =
          Float.round(unrealized_pl / (pos.entry_price * pos.quantity) * 100, 2)

        %{
          pos
          | current_price: new_price,
            unrealized_pl: unrealized_pl,
            unrealized_pl_percent: unrealized_pl_percent
        }
      end)

    total_pl = Enum.reduce(updated_positions, 0.0, fn pos, acc -> acc + pos.unrealized_pl end)
    total_pl_percent = if total_pl != 0, do: Float.round(total_pl / 50000 * 100, 2), else: 0.0

    {:noreply,
     socket
     |> assign(:open_positions_map, Map.new(updated_positions, fn pos -> {pos.id, pos} end))
     |> assign(:total_pl, total_pl)
     |> assign(:total_pl_percent, total_pl_percent)
     |> stream(:open_positions, updated_positions, reset: true)}
  end

  @impl true
  def handle_event("change_view", %{"view" => view}, socket) do
    view_atom = String.to_existing_atom(view)
    {:noreply, assign(socket, :view, view_atom)}
  end

  @impl true
  def handle_event("close_position", %{"position_id" => position_id}, socket) do
    case Map.get(socket.assigns.open_positions_map, position_id) do
      nil ->
        {:noreply, socket}

      position ->
        # Move to closed positions
        closed_position = %{
          id: "pos_c#{System.unique_integer([:positive])}",
          symbol: position.symbol,
          side: position.side,
          quantity: position.quantity,
          entry_price: position.entry_price,
          exit_price: position.current_price,
          realized_pl: position.unrealized_pl,
          realized_pl_percent: position.unrealized_pl_percent,
          opened_at: position.opened_at,
          closed_at: DateTime.utc_now(),
          hold_time_hours: DateTime.diff(DateTime.utc_now(), position.opened_at, :hour)
        }

        new_total_pl = socket.assigns.total_pl - position.unrealized_pl

        {:noreply,
         socket
         |> assign(
           :open_positions_map,
           Map.delete(socket.assigns.open_positions_map, position_id)
         )
         |> assign(
           :closed_positions_map,
           Map.put(socket.assigns.closed_positions_map, closed_position.id, closed_position)
         )
         |> assign(:open_count, socket.assigns.open_count - 1)
         |> assign(:closed_count, socket.assigns.closed_count + 1)
         |> assign(:total_pl, new_total_pl)
         |> stream_delete(:open_positions, position)
         |> stream_insert(:closed_positions, closed_position, at: 0)
         |> put_flash(:info, "Closed position for #{position.symbol}")}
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
            Positions
          </h1>
          <div class="flex gap-2">
            <button
              phx-click="change_view"
              phx-value-view="open"
              class={[
                "px-4 py-2 text-sm font-medium rounded-lg transition-colors",
                @view == :open && "bg-blue-600 text-white",
                @view != :open && "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
              ]}
            >
              Open ({@open_count})
            </button>
            <button
              phx-click="change_view"
              phx-value-view="closed"
              class={[
                "px-4 py-2 text-sm font-medium rounded-lg transition-colors",
                @view == :closed && "bg-blue-600 text-white",
                @view != :closed && "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
              ]}
            >
              Closed ({@closed_count})
            </button>
          </div>
        </div>

        <%!-- Portfolio Summary (only for open positions) --%>
        <div :if={@view == :open} class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
          <h2 class="text-lg font-semibold text-gray-900 dark:text-gray-100 mb-4">
            Portfolio Summary
          </h2>
          <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
            <div>
              <div class="text-sm text-gray-500 dark:text-gray-400 mb-1">Total Unrealized P&L</div>
              <div class={[
                "text-3xl font-bold",
                @total_pl >= 0 && "text-green-600 dark:text-green-400",
                @total_pl < 0 && "text-red-600 dark:text-red-400"
              ]}>
                {if @total_pl >= 0, do: "+"}${@total_pl}
              </div>
              <div class={[
                "text-sm",
                @total_pl >= 0 && "text-green-600 dark:text-green-400",
                @total_pl < 0 && "text-red-600 dark:text-red-400"
              ]}>
                {if @total_pl_percent >= 0, do: "+"}#{@total_pl_percent}%
              </div>
            </div>
            <div>
              <div class="text-sm text-gray-500 dark:text-gray-400 mb-1">Open Positions</div>
              <div class="text-3xl font-bold text-gray-900 dark:text-gray-100">
                {@open_count}
              </div>
            </div>
            <div>
              <div class="text-sm text-gray-500 dark:text-gray-400 mb-1">Positions Closed Today</div>
              <div class="text-3xl font-bold text-gray-900 dark:text-gray-100">
                0
              </div>
            </div>
          </div>
        </div>

        <%!-- Open Positions --%>
        <div :if={@view == :open} class="bg-white dark:bg-gray-800 rounded-lg shadow overflow-hidden">
          <div class="overflow-x-auto">
            <table class="w-full">
              <thead class="bg-gray-50 dark:bg-gray-900 border-b border-gray-200 dark:border-gray-700">
                <tr>
                  <th class="px-6 py-4 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Symbol
                  </th>
                  <th class="px-6 py-4 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Side
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Quantity
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Entry Price
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Current Price
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Unrealized P&L
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Stop Loss
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Take Profit
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Actions
                  </th>
                </tr>
              </thead>
              <tbody
                id="open-positions"
                phx-update="stream"
                class="divide-y divide-gray-200 dark:divide-gray-700"
              >
                <tr id="open-empty-state" class="hidden only:table-row">
                  <td colspan="9" class="text-center py-12">
                    <.icon name="hero-folder-open" class="w-12 h-12 mx-auto text-gray-400 mb-4" />
                    <h3 class="text-lg font-medium text-gray-900 dark:text-gray-100 mb-2">
                      No open positions
                    </h3>
                    <p class="text-gray-500 dark:text-gray-400">
                      Execute signals to open new positions
                    </p>
                  </td>
                </tr>
                <tr
                  :for={{dom_id, position} <- @streams.open_positions}
                  id={dom_id}
                  class="hover:bg-gray-50 dark:hover:bg-gray-700 transition-colors"
                >
                  <td class="px-6 py-4">
                    <div class="font-semibold text-gray-900 dark:text-gray-100">
                      {position.symbol}
                    </div>
                    <div class="text-xs text-gray-500 dark:text-gray-400">
                      Opened {Calendar.strftime(position.opened_at, "%b %d")}
                    </div>
                  </td>
                  <td class="px-6 py-4">
                    <span class={[
                      "px-2 py-1 text-xs font-semibold rounded-full",
                      position.side == :long &&
                        "bg-green-100 dark:bg-green-900 text-green-800 dark:text-green-200",
                      position.side == :short &&
                        "bg-red-100 dark:bg-red-900 text-red-800 dark:text-red-200"
                    ]}>
                      {position.side |> to_string() |> String.upcase()}
                    </span>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="font-medium text-gray-900 dark:text-gray-100">
                      {position.quantity}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="text-sm text-gray-600 dark:text-gray-400">
                      ${position.entry_price}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="font-medium text-gray-900 dark:text-gray-100">
                      ${position.current_price}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="flex flex-col items-end">
                      <span class={[
                        "font-medium",
                        position.unrealized_pl >= 0 && "text-green-600 dark:text-green-400",
                        position.unrealized_pl < 0 && "text-red-600 dark:text-red-400"
                      ]}>
                        {if position.unrealized_pl >= 0, do: "+"}${position.unrealized_pl}
                      </span>
                      <span class={[
                        "text-xs",
                        position.unrealized_pl >= 0 && "text-green-600 dark:text-green-400",
                        position.unrealized_pl < 0 && "text-red-600 dark:text-red-400"
                      ]}>
                        {if position.unrealized_pl_percent >= 0, do: "+"}#{position.unrealized_pl_percent}%
                      </span>
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="text-sm text-red-600 dark:text-red-400">
                      ${position.stop_loss}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="text-sm text-green-600 dark:text-green-400">
                      ${position.take_profit}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <button
                      phx-click="close_position"
                      phx-value-position_id={position.id}
                      class="px-3 py-1 bg-red-600 hover:bg-red-700 text-white text-sm font-medium rounded transition-colors"
                    >
                      Close
                    </button>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <%!-- Closed Positions --%>
        <div
          :if={@view == :closed}
          class="bg-white dark:bg-gray-800 rounded-lg shadow overflow-hidden"
        >
          <div class="overflow-x-auto">
            <table class="w-full">
              <thead class="bg-gray-50 dark:bg-gray-900 border-b border-gray-200 dark:border-gray-700">
                <tr>
                  <th class="px-6 py-4 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Symbol
                  </th>
                  <th class="px-6 py-4 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Side
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Quantity
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Entry Price
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Exit Price
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Realized P&L
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Hold Time
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Closed
                  </th>
                </tr>
              </thead>
              <tbody
                id="closed-positions"
                phx-update="stream"
                class="divide-y divide-gray-200 dark:divide-gray-700"
              >
                <tr id="closed-empty-state" class="hidden only:table-row">
                  <td colspan="8" class="text-center py-12">
                    <.icon name="hero-archive-box" class="w-12 h-12 mx-auto text-gray-400 mb-4" />
                    <h3 class="text-lg font-medium text-gray-900 dark:text-gray-100 mb-2">
                      No closed positions
                    </h3>
                    <p class="text-gray-500 dark:text-gray-400">
                      Closed positions will appear here
                    </p>
                  </td>
                </tr>
                <tr
                  :for={{dom_id, position} <- @streams.closed_positions}
                  id={dom_id}
                  class="hover:bg-gray-50 dark:hover:bg-gray-700 transition-colors"
                >
                  <td class="px-6 py-4">
                    <div class="font-semibold text-gray-900 dark:text-gray-100">
                      {position.symbol}
                    </div>
                  </td>
                  <td class="px-6 py-4">
                    <span class={[
                      "px-2 py-1 text-xs font-semibold rounded-full",
                      position.side == :long &&
                        "bg-green-100 dark:bg-green-900 text-green-800 dark:text-green-200",
                      position.side == :short &&
                        "bg-red-100 dark:bg-red-900 text-red-800 dark:text-red-200"
                    ]}>
                      {position.side |> to_string() |> String.upcase()}
                    </span>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="font-medium text-gray-900 dark:text-gray-100">
                      {position.quantity}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="text-sm text-gray-600 dark:text-gray-400">
                      ${position.entry_price}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="text-sm text-gray-600 dark:text-gray-400">
                      ${position.exit_price}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="flex flex-col items-end">
                      <span class={[
                        "font-medium",
                        position.realized_pl >= 0 && "text-green-600 dark:text-green-400",
                        position.realized_pl < 0 && "text-red-600 dark:text-red-400"
                      ]}>
                        {if position.realized_pl >= 0, do: "+"}${position.realized_pl}
                      </span>
                      <span class={[
                        "text-xs",
                        position.realized_pl >= 0 && "text-green-600 dark:text-green-400",
                        position.realized_pl < 0 && "text-red-600 dark:text-red-400"
                      ]}>
                        {if position.realized_pl_percent >= 0, do: "+"}#{position.realized_pl_percent}%
                      </span>
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="text-sm text-gray-600 dark:text-gray-400">
                      {position.hold_time_hours}h
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="text-xs text-gray-500 dark:text-gray-400">
                      {Calendar.strftime(position.closed_at, "%b %d, %I:%M %p")}
                    </div>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
