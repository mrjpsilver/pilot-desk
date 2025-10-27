defmodule PilotDeskWeb.WatchlistLive do
  use PilotDeskWeb, :live_view
  alias PilotDesk.Watchlist

  # Hardcoded demo user ID until we have authentication
  @demo_user_id 2

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      # Subscribe to real-time market data updates
      PilotDesk.MarketData.Server.subscribe_all()
    end

    # Load watchlist items from database
    items = load_watchlist_items()

    {:ok,
     socket
     |> assign(:page_title, "Watchlist")
     |> assign(:current_mode, :sandbox)
     |> assign(:current_page, :watchlist)
     |> assign(:search_form, to_form(%{"symbol" => ""}, as: :search))
     |> assign(:items_map, Map.new(items, fn item -> {item.symbol, item} end))
     |> assign(:item_count, length(items))
     |> assign(:gainers_count, Enum.count(items, fn item -> item.change >= 0 end))
     |> assign(:losers_count, Enum.count(items, fn item -> item.change < 0 end))
     |> stream(:watchlist_items, items)}
  end

  defp load_watchlist_items do
    # Load from database using Watchlist context
    watchlist_items = Watchlist.list_user_items(@demo_user_id)

    # Get initial market data for symbols
    market_data = PilotDesk.MarketData.Server.get_all_prices()

    # Transform database items to display format with live market data
    Enum.map(watchlist_items, fn db_item ->
      data = Map.get(market_data, db_item.symbol, %{
        price: 0.0,
        change: 0.0,
        change_percent: 0.0,
        volume: 0
      })

      %{
        id: Integer.to_string(db_item.id),
        db_id: db_item.id,
        symbol: db_item.symbol,
        name: get_symbol_name(db_item.symbol),
        notes: db_item.notes,
        price: data.price,
        change: data.change,
        change_percent: data.change_percent,
        volume: format_volume(data.volume),
        added_at: db_item.added_at
      }
    end)
  end

  defp get_symbol_name(symbol) do
    # In a real app, this would come from a symbol lookup service
    case symbol do
      "AAPL" -> "Apple Inc."
      "MSFT" -> "Microsoft Corporation"
      "GOOGL" -> "Alphabet Inc."
      "TSLA" -> "Tesla, Inc."
      "NVDA" -> "NVIDIA Corporation"
      "SPY" -> "SPDR S&P 500 ETF"
      _ -> "#{symbol} Company"
    end
  end

  @impl true
  def handle_info({:market_update, market_data}, socket) do
    # Update watchlist items with real-time market data
    updated_items =
      socket.assigns.items_map
      |> Map.values()
      |> Enum.map(fn item ->
        case Map.get(market_data, item.symbol) do
          nil ->
            item

          data ->
            %{
              item
              | price: data.price,
                change: data.change,
                change_percent: data.change_percent,
                volume: format_volume(data.volume)
            }
        end
      end)

    {:noreply,
     socket
     |> assign(:items_map, Map.new(updated_items, fn item -> {item.symbol, item} end))
     |> assign(:gainers_count, Enum.count(updated_items, fn item -> item.change >= 0 end))
     |> assign(:losers_count, Enum.count(updated_items, fn item -> item.change < 0 end))
     |> stream(:watchlist_items, updated_items, reset: true)}
  end

  defp format_volume(volume) when is_integer(volume) do
    cond do
      volume >= 1_000_000 -> "#{Float.round(volume / 1_000_000, 1)}M"
      volume >= 1_000 -> "#{Float.round(volume / 1_000, 1)}K"
      true -> "#{volume}"
    end
  end

  @impl true
  def handle_event("search", %{"search" => %{"symbol" => symbol}}, socket) do
    # In a real app, this would search for symbols
    # For now, just update the form
    {:noreply, assign(socket, :search_form, to_form(%{"symbol" => symbol}, as: :search))}
  end

  @impl true
  def handle_event("add_symbol", %{"search" => %{"symbol" => symbol}}, socket) when symbol != "" do
    symbol_upper = String.upcase(String.trim(symbol))

    # Check if already in watchlist
    if Map.has_key?(socket.assigns.items_map, symbol_upper) do
      {:noreply,
       socket
       |> put_flash(:error, "#{symbol_upper} is already in your watchlist")
       |> assign(:search_form, to_form(%{"symbol" => ""}, as: :search))}
    else
      # Add to database
      case Watchlist.add_symbol(@demo_user_id, symbol_upper, "") do
        {:ok, db_item} ->
          # Get current market data
          market_data = PilotDesk.MarketData.Server.get_all_prices()
          data = Map.get(market_data, symbol_upper, %{
            price: 0.0,
            change: 0.0,
            change_percent: 0.0,
            volume: 0
          })

          new_item = %{
            id: Integer.to_string(db_item.id),
            db_id: db_item.id,
            symbol: db_item.symbol,
            name: get_symbol_name(db_item.symbol),
            notes: db_item.notes,
            price: data.price,
            change: data.change,
            change_percent: data.change_percent,
            volume: format_volume(data.volume),
            added_at: db_item.added_at
          }

          {:noreply,
           socket
           |> assign(:items_map, Map.put(socket.assigns.items_map, symbol_upper, new_item))
           |> assign(:item_count, socket.assigns.item_count + 1)
           |> assign(
             :gainers_count,
             if(data.change >= 0, do: socket.assigns.gainers_count + 1, else: socket.assigns.gainers_count)
           )
           |> assign(
             :losers_count,
             if(data.change < 0, do: socket.assigns.losers_count + 1, else: socket.assigns.losers_count)
           )
           |> stream_insert(:watchlist_items, new_item, at: 0)
           |> assign(:search_form, to_form(%{"symbol" => ""}, as: :search))
           |> put_flash(:info, "Added #{symbol_upper} to watchlist")}

        {:error, :already_exists} ->
          {:noreply,
           socket
           |> put_flash(:error, "#{symbol_upper} is already in your watchlist")
           |> assign(:search_form, to_form(%{"symbol" => ""}, as: :search))}

        {:error, _changeset} ->
          {:noreply,
           socket
           |> put_flash(:error, "Failed to add #{symbol_upper} to watchlist")
           |> assign(:search_form, to_form(%{"symbol" => ""}, as: :search))}
      end
    end
  end

  @impl true
  def handle_event("add_symbol", %{"search" => %{"symbol" => ""}}, socket) do
    {:noreply, put_flash(socket, :error, "Please enter a symbol")}
  end

  @impl true
  def handle_event("remove_symbol", %{"symbol" => symbol}, socket) do
    case Map.get(socket.assigns.items_map, symbol) do
      nil ->
        {:noreply, socket}

      item ->
        # Remove from database
        case Watchlist.remove_symbol(@demo_user_id, symbol) do
          {:ok, _} ->
            {:noreply,
             socket
             |> assign(:items_map, Map.delete(socket.assigns.items_map, symbol))
             |> assign(:item_count, socket.assigns.item_count - 1)
             |> assign(
               :gainers_count,
               if(item.change >= 0,
                 do: socket.assigns.gainers_count - 1,
                 else: socket.assigns.gainers_count
               )
             )
             |> assign(
               :losers_count,
               if(item.change < 0,
                 do: socket.assigns.losers_count - 1,
                 else: socket.assigns.losers_count
               )
             )
             |> stream_delete(:watchlist_items, item)
             |> put_flash(:info, "Removed #{symbol} from watchlist")}

          {:error, _} ->
            {:noreply, put_flash(socket, :error, "Failed to remove #{symbol} from watchlist")}
        end
    end
  end

  @impl true
  def handle_event("quick_trade", %{"symbol" => symbol, "action" => action}, socket) do
    {:noreply, put_flash(socket, :info, "Quick #{action} for #{symbol} - feature coming soon!")}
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
            Watchlist
          </h1>
          <div class="text-sm text-gray-500 dark:text-gray-400">
            Real-time updates every 2 seconds
          </div>
        </div>

        <%!-- Search Bar --%>
        <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
          <.form for={@search_form} phx-submit="add_symbol" id="search-form" class="flex gap-3">
            <div class="flex-1">
              <.input
                field={@search_form[:symbol]}
                type="text"
                placeholder="Enter symbol (e.g., AAPL, MSFT)"
                phx-debounce="300"
                class="w-full"
              />
            </div>
            <button
              type="submit"
              class="px-6 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors flex items-center gap-2"
            >
              <.icon name="hero-plus" class="w-5 h-5" /> Add to Watchlist
            </button>
          </.form>
        </div>

        <%!-- Watchlist Table --%>
        <div class="bg-white dark:bg-gray-800 rounded-lg shadow overflow-hidden">
          <div class="overflow-x-auto">
            <table class="w-full">
              <thead class="bg-gray-50 dark:bg-gray-900 border-b border-gray-200 dark:border-gray-700">
                <tr>
                  <th class="px-6 py-4 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Symbol
                  </th>
                  <th class="px-6 py-4 text-left text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Name
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Price
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Change
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Volume
                  </th>
                  <th class="px-6 py-4 text-right text-xs font-medium text-gray-500 dark:text-gray-400 uppercase tracking-wider">
                    Actions
                  </th>
                </tr>
              </thead>
              <tbody
                id="watchlist"
                phx-update="stream"
                class="divide-y divide-gray-200 dark:divide-gray-700"
              >
                <tr id="empty-state" class="hidden only:table-row">
                  <td colspan="6" class="text-center py-12">
                    <.icon name="hero-eye-slash" class="w-12 h-12 mx-auto text-gray-400 mb-4" />
                    <h3 class="text-lg font-medium text-gray-900 dark:text-gray-100 mb-2">
                      No symbols in watchlist
                    </h3>
                    <p class="text-gray-500 dark:text-gray-400">
                      Add symbols using the search bar above to start tracking prices
                    </p>
                  </td>
                </tr>
                <tr
                  :for={{dom_id, item} <- @streams.watchlist_items}
                  id={dom_id}
                  class="hover:bg-gray-50 dark:hover:bg-gray-700 transition-colors"
                >
                  <td class="px-6 py-4">
                    <div class="font-semibold text-gray-900 dark:text-gray-100">
                      {item.symbol}
                    </div>
                  </td>
                  <td class="px-6 py-4">
                    <div class="text-sm text-gray-600 dark:text-gray-400">
                      {item.name}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="font-medium text-gray-900 dark:text-gray-100">
                      ${item.price}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="flex flex-col items-end gap-1">
                      <span class={[
                        "font-medium",
                        item.change >= 0 && "text-green-600 dark:text-green-400",
                        item.change < 0 && "text-red-600 dark:text-red-400"
                      ]}>
                        {if item.change >= 0, do: "+"}${item.change}
                      </span>
                      <span class={[
                        "text-xs",
                        item.change >= 0 && "text-green-600 dark:text-green-400",
                        item.change < 0 && "text-red-600 dark:text-red-400"
                      ]}>
                        {if item.change_percent >= 0, do: "+"}#{item.change_percent}%
                      </span>
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="text-sm text-gray-600 dark:text-gray-400">
                      {item.volume}
                    </div>
                  </td>
                  <td class="px-6 py-4 text-right">
                    <div class="flex items-center justify-end gap-2">
                      <button
                        phx-click="quick_trade"
                        phx-value-symbol={item.symbol}
                        phx-value-action="buy"
                        class="px-3 py-1.5 bg-green-600 hover:bg-green-700 text-white text-sm font-medium rounded transition-colors"
                      >
                        Buy
                      </button>
                      <button
                        phx-click="quick_trade"
                        phx-value-symbol={item.symbol}
                        phx-value-action="sell"
                        class="px-3 py-1.5 bg-red-600 hover:bg-red-700 text-white text-sm font-medium rounded transition-colors"
                      >
                        Sell
                      </button>
                      <button
                        phx-click="remove_symbol"
                        phx-value-symbol={item.symbol}
                        class="p-1.5 text-gray-400 hover:text-red-600 dark:hover:text-red-400 transition-colors"
                        title="Remove from watchlist"
                      >
                        <.icon name="hero-x-mark" class="w-5 h-5" />
                      </button>
                    </div>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <%!-- Stats Summary --%>
        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div class="flex items-center gap-3">
              <.icon name="hero-chart-bar" class="w-8 h-8 text-blue-600 dark:text-blue-400" />
              <div>
                <div class="text-sm text-gray-500 dark:text-gray-400">Symbols Tracked</div>
                <div class="text-2xl font-bold text-gray-900 dark:text-gray-100">
                  {@item_count}
                </div>
              </div>
            </div>
          </div>

          <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div class="flex items-center gap-3">
              <.icon name="hero-arrow-trending-up" class="w-8 h-8 text-green-600 dark:text-green-400" />
              <div>
                <div class="text-sm text-gray-500 dark:text-gray-400">Gainers</div>
                <div class="text-2xl font-bold text-gray-900 dark:text-gray-100">
                  {@gainers_count}
                </div>
              </div>
            </div>
          </div>

          <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div class="flex items-center gap-3">
              <.icon name="hero-arrow-trending-down" class="w-8 h-8 text-red-600 dark:text-red-400" />
              <div>
                <div class="text-sm text-gray-500 dark:text-gray-400">Losers</div>
                <div class="text-2xl font-bold text-gray-900 dark:text-gray-100">
                  {@losers_count}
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
