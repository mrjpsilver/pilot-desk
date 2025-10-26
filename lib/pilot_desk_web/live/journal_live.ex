defmodule PilotDeskWeb.JournalLive do
  use PilotDeskWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    entries = mock_journal_entries()

    {:ok,
     socket
     |> assign(:page_title, "Trading Journal")
     |> assign(:current_mode, :sandbox)
     |> assign(:current_page, :journal)
     |> assign(:filter, :all)
     |> assign(:show_form, false)
     |> assign(
       :entry_form,
       to_form(%{"title" => "", "content" => "", "tags" => "", "mood" => "neutral"}, as: :entry)
     )
     |> assign(:entries_map, Map.new(entries, fn entry -> {entry.id, entry} end))
     |> assign(:entry_count, length(entries))
     |> stream(:entries, entries)}
  end

  defp mock_journal_entries do
    [
      %{
        id: "entry_1",
        title: "Strong AAPL Momentum Trade",
        content:
          "Entered AAPL long at $176.18 based on breakout above resistance. Strong volume confirmed the move. Set stop at $174 (1.2% risk) and target at $182 (3.3% reward). Risk/reward ratio of 2.75:1 was excellent. Trade is playing out well so far with unrealized gain of +1.3%.",
        mood: :positive,
        tags: ["momentum", "breakout", "AAPL"],
        trade_reference: "AAPL LONG",
        created_at: ~U[2025-01-26 10:30:00Z],
        performance_notes: "Following plan perfectly, not getting greedy"
      },
      %{
        id: "entry_2",
        title: "Lesson: Patience in Entry Timing",
        content:
          "Waited for NVDA to pull back to support instead of chasing the initial spike. This patience resulted in a much better entry price and risk/reward setup. The 30-minute consolidation gave me the confirmation I needed.",
        mood: :neutral,
        tags: ["lesson", "patience", "entry-timing", "NVDA"],
        trade_reference: "NVDA LONG",
        created_at: ~U[2025-01-25 14:15:00Z],
        performance_notes: "Improved discipline in waiting for setups"
      },
      %{
        id: "entry_3",
        title: "TSLA Short - Perfect Setup",
        content:
          "Bearish divergence on RSI with price making new highs. Volume declining on the move up. Entered short at $199.76 with conviction. This is exactly the type of setup I've been studying. Stop set at $205 to allow for some wiggle room.",
        mood: :positive,
        tags: ["short", "divergence", "RSI", "TSLA"],
        trade_reference: "TSLA SHORT",
        created_at: ~U[2025-01-24 11:00:00Z],
        performance_notes: "Technical analysis paying off"
      },
      %{
        id: "entry_4",
        title: "Mistake: MSFT Stop Too Tight",
        content:
          "Got stopped out of MSFT for a loss because my stop was too tight. In hindsight, I should have given it more breathing room below the recent low. The setup was correct but my risk management was flawed. Will increase stop distance to 1.5 ATR instead of 1 ATR.",
        mood: :negative,
        tags: ["mistake", "stop-loss", "risk-management", "MSFT"],
        trade_reference: "MSFT LONG",
        created_at: ~U[2025-01-23 16:45:00Z],
        performance_notes: "Learn from this - stops need proper placement"
      },
      %{
        id: "entry_5",
        title: "Market Analysis - Tech Strength",
        content:
          "Overall tech sector showing strength. NVDA, AAPL, and GOOGL all near highs. However, watching for signs of exhaustion. VIX is low which could indicate complacency. Planning to be more selective with entries and possibly scale down position sizes if volatility picks up.",
        mood: :neutral,
        tags: ["market-analysis", "tech-sector", "risk"],
        trade_reference: nil,
        created_at: ~U[2025-01-23 09:00:00Z],
        performance_notes: "Staying aware of broader market context"
      },
      %{
        id: "entry_6",
        title: "Win: GOOGL Profit Target Hit",
        content:
          "GOOGL hit my profit target exactly where I planned it. Took profits at $145.63 for a +1.3% gain. The discipline to set targets and actually take profits when hit is improving. Previously I would have gotten greedy and held too long.",
        mood: :positive,
        tags: ["win", "discipline", "profit-target", "GOOGL"],
        trade_reference: "GOOGL LONG",
        created_at: ~U[2025-01-22 13:30:00Z],
        performance_notes: "Execution getting better"
      }
    ]
  end

  @impl true
  def handle_event("toggle_form", _params, socket) do
    {:noreply, assign(socket, :show_form, !socket.assigns.show_form)}
  end

  @impl true
  def handle_event("filter_entries", %{"filter" => filter}, socket) do
    filter_atom = String.to_existing_atom(filter)
    {:noreply, assign(socket, :filter, filter_atom)}
  end

  @impl true
  def handle_event("create_entry", %{"entry" => entry_params}, socket) do
    title = entry_params["title"]
    content = entry_params["content"]
    tags_input = entry_params["tags"]
    mood = entry_params["mood"]

    if title != "" and content != "" do
      tags =
        tags_input |> String.split(",") |> Enum.map(&String.trim/1) |> Enum.reject(&(&1 == ""))

      new_entry = %{
        id: "entry_#{System.unique_integer([:positive])}",
        title: title,
        content: content,
        mood: String.to_existing_atom(mood),
        tags: tags,
        trade_reference: nil,
        created_at: DateTime.utc_now(),
        performance_notes: ""
      }

      {:noreply,
       socket
       |> assign(:entries_map, Map.put(socket.assigns.entries_map, new_entry.id, new_entry))
       |> assign(:entry_count, socket.assigns.entry_count + 1)
       |> stream_insert(:entries, new_entry, at: 0)
       |> assign(:show_form, false)
       |> assign(
         :entry_form,
         to_form(%{"title" => "", "content" => "", "tags" => "", "mood" => "neutral"}, as: :entry)
       )
       |> put_flash(:info, "Journal entry created")}
    else
      {:noreply, put_flash(socket, :error, "Please fill in title and content")}
    end
  end

  @impl true
  def handle_event("delete_entry", %{"entry_id" => entry_id}, socket) do
    case Map.get(socket.assigns.entries_map, entry_id) do
      nil ->
        {:noreply, socket}

      entry ->
        {:noreply,
         socket
         |> assign(:entries_map, Map.delete(socket.assigns.entries_map, entry_id))
         |> assign(:entry_count, socket.assigns.entry_count - 1)
         |> stream_delete(:entries, entry)
         |> put_flash(:info, "Journal entry deleted")}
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
              Trading Journal
            </h1>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">
              {@entry_count} total entries
            </p>
          </div>
          <button
            phx-click="toggle_form"
            class="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors flex items-center gap-2"
          >
            <.icon name="hero-plus" class="w-5 h-5" /> New Entry
          </button>
        </div>

        <%!-- Entry Creation Form --%>
        <div :if={@show_form} class="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
          <div class="flex items-center justify-between mb-4">
            <h2 class="text-xl font-semibold text-gray-900 dark:text-gray-100">
              Create Journal Entry
            </h2>
            <button
              phx-click="toggle_form"
              class="text-gray-400 hover:text-gray-600 dark:hover:text-gray-300"
            >
              <.icon name="hero-x-mark" class="w-6 h-6" />
            </button>
          </div>
          <.form for={@entry_form} phx-submit="create_entry" class="space-y-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                Title
              </label>
              <.input
                field={@entry_form[:title]}
                type="text"
                placeholder="Give your entry a title"
                class="w-full"
              />
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                Content
              </label>
              <.input
                field={@entry_form[:content]}
                type="textarea"
                placeholder="Write your thoughts, lessons, and observations..."
                class="w-full min-h-32"
              />
            </div>
            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                  Tags (comma separated)
                </label>
                <.input
                  field={@entry_form[:tags]}
                  type="text"
                  placeholder="lesson, mistake, win, etc."
                  class="w-full"
                />
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-2">
                  Mood
                </label>
                <.input
                  field={@entry_form[:mood]}
                  type="select"
                  options={[
                    {"Positive", "positive"},
                    {"Neutral", "neutral"},
                    {"Negative", "negative"}
                  ]}
                  class="w-full"
                />
              </div>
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
                Save Entry
              </button>
            </div>
          </.form>
        </div>

        <%!-- Filters --%>
        <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-4">
          <div class="flex items-center gap-2">
            <span class="text-sm font-medium text-gray-700 dark:text-gray-300">Filter:</span>
            <button
              phx-click="filter_entries"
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
              phx-click="filter_entries"
              phx-value-filter="positive"
              class={[
                "px-3 py-1 text-sm font-medium rounded transition-colors",
                @filter == :positive && "bg-green-600 text-white",
                @filter != :positive &&
                  "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
              ]}
            >
              Wins
            </button>
            <button
              phx-click="filter_entries"
              phx-value-filter="negative"
              class={[
                "px-3 py-1 text-sm font-medium rounded transition-colors",
                @filter == :negative && "bg-red-600 text-white",
                @filter != :negative &&
                  "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
              ]}
            >
              Lessons
            </button>
            <button
              phx-click="filter_entries"
              phx-value-filter="neutral"
              class={[
                "px-3 py-1 text-sm font-medium rounded transition-colors",
                @filter == :neutral && "bg-gray-600 text-white",
                @filter != :neutral && "bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300"
              ]}
            >
              Analysis
            </button>
          </div>
        </div>

        <%!-- Journal Entries --%>
        <div id="entries" phx-update="stream" class="space-y-4">
          <div id="entries-empty-state" class="hidden only:block">
            <div class="bg-white dark:bg-gray-800 rounded-lg shadow p-12 text-center">
              <.icon name="hero-book-open" class="w-12 h-12 mx-auto text-gray-400 mb-4" />
              <h3 class="text-lg font-medium text-gray-900 dark:text-gray-100 mb-2">
                No journal entries yet
              </h3>
              <p class="text-gray-500 dark:text-gray-400 mb-4">
                Start documenting your trading journey
              </p>
              <button
                phx-click="toggle_form"
                class="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-lg transition-colors"
              >
                Create First Entry
              </button>
            </div>
          </div>

          <div
            :for={{dom_id, entry} <- @streams.entries}
            :if={@filter == :all or entry.mood == @filter}
            id={dom_id}
            class="bg-white dark:bg-gray-800 rounded-lg shadow p-6 hover:shadow-lg transition-shadow"
          >
            <div class="flex items-start justify-between mb-3">
              <div class="flex-1">
                <div class="flex items-center gap-3 mb-2">
                  <h3 class="text-xl font-semibold text-gray-900 dark:text-gray-100">
                    {entry.title}
                  </h3>
                  <span class={[
                    "px-2 py-1 text-xs font-medium rounded",
                    entry.mood == :positive &&
                      "bg-green-100 dark:bg-green-900 text-green-800 dark:text-green-200",
                    entry.mood == :neutral &&
                      "bg-gray-100 dark:bg-gray-700 text-gray-800 dark:text-gray-200",
                    entry.mood == :negative &&
                      "bg-red-100 dark:bg-red-900 text-red-800 dark:text-red-200"
                  ]}>
                    {case entry.mood do
                      :positive -> "Win"
                      :neutral -> "Analysis"
                      :negative -> "Lesson"
                    end}
                  </span>
                </div>
                <div class="text-xs text-gray-500 dark:text-gray-400">
                  {Calendar.strftime(entry.created_at, "%B %d, %Y at %I:%M %p")}
                </div>
              </div>
              <button
                phx-click="delete_entry"
                phx-value-entry_id={entry.id}
                class="text-gray-400 hover:text-red-600 dark:hover:text-red-400 transition-colors"
                title="Delete entry"
              >
                <.icon name="hero-trash" class="w-5 h-5" />
              </button>
            </div>

            <p class="text-gray-700 dark:text-gray-300 mb-4 whitespace-pre-line">
              {entry.content}
            </p>

            <div :if={entry.trade_reference} class="mb-3">
              <span class="inline-flex items-center gap-1 px-2 py-1 bg-blue-100 dark:bg-blue-900 text-blue-800 dark:text-blue-200 text-xs font-medium rounded">
                <.icon name="hero-arrow-trending-up" class="w-3 h-3" />
                {entry.trade_reference}
              </span>
            </div>

            <div :if={length(entry.tags) > 0} class="flex flex-wrap gap-2 mb-3">
              <span
                :for={tag <- entry.tags}
                class="px-2 py-1 bg-gray-100 dark:bg-gray-700 text-gray-700 dark:text-gray-300 text-xs rounded"
              >
                #{tag}
              </span>
            </div>

            <div
              :if={entry.performance_notes != ""}
              class="border-t border-gray-200 dark:border-gray-700 pt-3"
            >
              <div class="text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">
                Performance Notes
              </div>
              <p class="text-sm text-gray-600 dark:text-gray-400 italic">
                {entry.performance_notes}
              </p>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
