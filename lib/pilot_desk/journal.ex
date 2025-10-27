defmodule PilotDesk.Journal do
  @moduledoc """
  The Journal context handles trading journal entries.

  This includes:
  - Journal entry CRUD operations
  - Pre-trade planning documentation
  - Post-trade review and reflection
  - Emotional state tracking
  - Tag-based organization
  """

  import Ecto.Query, warn: false
  alias PilotDesk.Repo
  alias PilotDesk.Journal.Entry

  @doc """
  Returns the list of journal entries.

  ## Examples

      iex> list_entries()
      [%Entry{}, ...]

  """
  def list_entries do
    Entry
    |> order_by([e], desc: e.entry_date)
    |> Repo.all()
  end

  @doc """
  Returns the list of journal entries for a specific user.

  ## Examples

      iex> list_user_entries(user_id)
      [%Entry{}, ...]

  """
  def list_user_entries(user_id) do
    Entry
    |> where([e], e.user_id == ^user_id)
    |> order_by([e], desc: e.entry_date)
    |> Repo.all()
  end

  @doc """
  Returns the list of journal entries for a specific user and symbol.

  ## Examples

      iex> list_user_symbol_entries(user_id, "AAPL")
      [%Entry{}, ...]

  """
  def list_user_symbol_entries(user_id, symbol) do
    Entry
    |> where([e], e.user_id == ^user_id and e.symbol == ^symbol)
    |> order_by([e], desc: e.entry_date)
    |> Repo.all()
  end

  @doc """
  Returns the list of journal entries for a specific user with a given tag.

  ## Examples

      iex> list_user_entries_by_tag(user_id, "winner")
      [%Entry{}, ...]

  """
  def list_user_entries_by_tag(user_id, tag) do
    Entry
    |> where([e], e.user_id == ^user_id)
    |> where([e], ^tag in e.tags)
    |> order_by([e], desc: e.entry_date)
    |> Repo.all()
  end

  @doc """
  Returns the list of journal entries for a specific user within a date range.

  ## Examples

      iex> list_user_entries_by_date_range(user_id, ~D[2025-01-01], ~D[2025-01-31])
      [%Entry{}, ...]

  """
  def list_user_entries_by_date_range(user_id, start_date, end_date) do
    Entry
    |> where([e], e.user_id == ^user_id)
    |> where([e], e.entry_date >= ^start_date and e.entry_date <= ^end_date)
    |> order_by([e], desc: e.entry_date)
    |> Repo.all()
  end

  @doc """
  Gets a single journal entry.

  Raises `Ecto.NoResultsError` if the Entry does not exist.

  ## Examples

      iex> get_entry!(123)
      %Entry{}

      iex> get_entry!(456)
      ** (Ecto.NoResultsError)

  """
  def get_entry!(id), do: Repo.get!(Entry, id)

  @doc """
  Gets a journal entry by trade_id.

  Returns `nil` if no entry exists for the trade.

  ## Examples

      iex> get_entry_by_trade(trade_id)
      %Entry{}

  """
  def get_entry_by_trade(trade_id) do
    Entry
    |> where([e], e.trade_id == ^trade_id)
    |> Repo.one()
  end

  @doc """
  Creates a journal entry.

  ## Examples

      iex> create_entry(%{field: value})
      {:ok, %Entry{}}

      iex> create_entry(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_entry(attrs \\ %{}) do
    attrs_with_defaults = Map.merge(
      %{
        entry_date: Date.utc_today(),
        tags: []
      },
      attrs
    )

    %Entry{}
    |> Entry.changeset(attrs_with_defaults)
    |> Repo.insert()
  end

  @doc """
  Updates a journal entry.

  ## Examples

      iex> update_entry(entry, %{field: new_value})
      {:ok, %Entry{}}

      iex> update_entry(entry, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_entry(%Entry{} = entry, attrs) do
    entry
    |> Entry.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a journal entry.

  ## Examples

      iex> delete_entry(entry)
      {:ok, %Entry{}}

      iex> delete_entry(entry)
      {:error, %Ecto.Changeset{}}

  """
  def delete_entry(%Entry{} = entry) do
    Repo.delete(entry)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking entry changes.

  ## Examples

      iex> change_entry(entry)
      %Ecto.Changeset{data: %Entry{}}

  """
  def change_entry(%Entry{} = entry, attrs \\ %{}) do
    Entry.changeset(entry, attrs)
  end

  @doc """
  Adds a tag to a journal entry.

  ## Examples

      iex> add_tag(entry, "winner")
      {:ok, %Entry{}}

  """
  def add_tag(%Entry{} = entry, tag) do
    current_tags = entry.tags || []

    if tag in current_tags do
      {:ok, entry}
    else
      new_tags = [tag | current_tags] |> Enum.uniq()
      update_entry(entry, %{tags: new_tags})
    end
  end

  @doc """
  Removes a tag from a journal entry.

  ## Examples

      iex> remove_tag(entry, "winner")
      {:ok, %Entry{}}

  """
  def remove_tag(%Entry{} = entry, tag) do
    current_tags = entry.tags || []
    new_tags = Enum.reject(current_tags, fn t -> t == tag end)
    update_entry(entry, %{tags: new_tags})
  end

  @doc """
  Updates the pre-trade plan for a journal entry.

  ## Examples

      iex> update_pre_trade_plan(entry, "Plan to buy at support level...")
      {:ok, %Entry{}}

  """
  def update_pre_trade_plan(%Entry{} = entry, pre_trade_plan) do
    update_entry(entry, %{pre_trade_plan: pre_trade_plan})
  end

  @doc """
  Updates the execution notes for a journal entry.

  ## Examples

      iex> update_execution_notes(entry, "Entered position at $150.00...")
      {:ok, %Entry{}}

  """
  def update_execution_notes(%Entry{} = entry, execution_notes) do
    update_entry(entry, %{execution_notes: execution_notes})
  end

  @doc """
  Updates the post-trade review for a journal entry.

  ## Examples

      iex> update_post_trade_review(entry, "Trade went well, followed plan...")
      {:ok, %Entry{}}

  """
  def update_post_trade_review(%Entry{} = entry, post_trade_review) do
    update_entry(entry, %{post_trade_review: post_trade_review})
  end

  @doc """
  Updates the emotional state for a journal entry.

  ## Examples

      iex> update_emotional_state(entry, "confident")
      {:ok, %Entry{}}

  """
  def update_emotional_state(%Entry{} = entry, emotional_state) do
    update_entry(entry, %{emotional_state: emotional_state})
  end

  @doc """
  Gets all unique tags used by a user.

  ## Examples

      iex> get_user_tags(user_id)
      ["winner", "loser", "breakout", "momentum"]

  """
  def get_user_tags(user_id) do
    Entry
    |> where([e], e.user_id == ^user_id)
    |> select([e], e.tags)
    |> Repo.all()
    |> List.flatten()
    |> Enum.uniq()
    |> Enum.sort()
  end

  @doc """
  Counts journal entries by emotional state for a user.

  ## Examples

      iex> count_by_emotional_state(user_id)
      %{"confident" => 10, "anxious" => 5, "neutral" => 8}

  """
  def count_by_emotional_state(user_id) do
    Entry
    |> where([e], e.user_id == ^user_id)
    |> group_by([e], e.emotional_state)
    |> select([e], {e.emotional_state, count(e.id)})
    |> Repo.all()
    |> Enum.into(%{})
  end

  @doc """
  Gets the most recent entries for a user (limited to n entries).

  ## Examples

      iex> get_recent_entries(user_id, 10)
      [%Entry{}, ...]

  """
  def get_recent_entries(user_id, limit \\ 10) do
    Entry
    |> where([e], e.user_id == ^user_id)
    |> order_by([e], desc: e.entry_date)
    |> limit(^limit)
    |> Repo.all()
  end

  @doc """
  Searches journal entries by keyword in any text field.

  ## Examples

      iex> search_entries(user_id, "support level")
      [%Entry{}, ...]

  """
  def search_entries(user_id, keyword) do
    search_pattern = "%#{keyword}%"

    Entry
    |> where([e], e.user_id == ^user_id)
    |> where([e],
      ilike(e.pre_trade_plan, ^search_pattern) or
      ilike(e.execution_notes, ^search_pattern) or
      ilike(e.post_trade_review, ^search_pattern)
    )
    |> order_by([e], desc: e.entry_date)
    |> Repo.all()
  end
end
