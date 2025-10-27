defmodule PilotDesk.Watchlist do
  @moduledoc """
  The Watchlist context handles user watchlists for tracking symbols.

  This includes:
  - Adding/removing symbols from watchlist
  - Viewing watchlist items with notes
  - Organizing and searching watchlist
  """

  import Ecto.Query, warn: false
  alias PilotDesk.Repo
  alias PilotDesk.Watchlist.Item

  @doc """
  Returns the list of watchlist items.

  ## Examples

      iex> list_items()
      [%Item{}, ...]

  """
  def list_items do
    Repo.all(Item)
  end

  @doc """
  Returns the list of watchlist items for a specific user.

  ## Examples

      iex> list_user_items(user_id)
      [%Item{}, ...]

  """
  def list_user_items(user_id) do
    Item
    |> where([i], i.user_id == ^user_id)
    |> order_by([i], desc: i.added_at)
    |> Repo.all()
  end

  @doc """
  Gets a single watchlist item.

  Raises `Ecto.NoResultsError` if the Item does not exist.

  ## Examples

      iex> get_item!(123)
      %Item{}

      iex> get_item!(456)
      ** (Ecto.NoResultsError)

  """
  def get_item!(id), do: Repo.get!(Item, id)

  @doc """
  Gets a watchlist item by user_id and symbol.

  Returns `nil` if the item does not exist.

  ## Examples

      iex> get_user_item_by_symbol(user_id, "AAPL")
      %Item{}

  """
  def get_user_item_by_symbol(user_id, symbol) do
    Item
    |> where([i], i.user_id == ^user_id and i.symbol == ^symbol)
    |> Repo.one()
  end

  @doc """
  Checks if a symbol is in a user's watchlist.

  ## Examples

      iex> symbol_in_watchlist?(user_id, "AAPL")
      true

  """
  def symbol_in_watchlist?(user_id, symbol) do
    Item
    |> where([i], i.user_id == ^user_id and i.symbol == ^symbol)
    |> Repo.exists?()
  end

  @doc """
  Creates a watchlist item.

  ## Examples

      iex> create_item(%{field: value})
      {:ok, %Item{}}

      iex> create_item(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_item(attrs \\ %{}) do
    attrs_with_defaults = attrs
      |> Map.put_new(:added_at, DateTime.utc_now())

    %Item{}
    |> Item.changeset(attrs_with_defaults)
    |> Repo.insert()
  end

  @doc """
  Updates a watchlist item.

  ## Examples

      iex> update_item(item, %{field: new_value})
      {:ok, %Item{}}

      iex> update_item(item, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_item(%Item{} = item, attrs) do
    item
    |> Item.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a watchlist item.

  ## Examples

      iex> delete_item(item)
      {:ok, %Item{}}

      iex> delete_item(item)
      {:error, %Ecto.Changeset{}}

  """
  def delete_item(%Item{} = item) do
    Repo.delete(item)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking item changes.

  ## Examples

      iex> change_item(item)
      %Ecto.Changeset{data: %Item{}}

  """
  def change_item(%Item{} = item, attrs \\ %{}) do
    Item.changeset(item, attrs)
  end

  @doc """
  Adds a symbol to a user's watchlist.

  ## Examples

      iex> add_symbol(user_id, "AAPL", "Tech stock to watch")
      {:ok, %Item{}}

  """
  def add_symbol(user_id, symbol, notes \\ "") do
    if symbol_in_watchlist?(user_id, symbol) do
      {:error, :already_exists}
    else
      create_item(%{
        user_id: user_id,
        symbol: symbol,
        notes: notes
      })
    end
  end

  @doc """
  Removes a symbol from a user's watchlist.

  ## Examples

      iex> remove_symbol(user_id, "AAPL")
      {:ok, %Item{}}

  """
  def remove_symbol(user_id, symbol) do
    case get_user_item_by_symbol(user_id, symbol) do
      nil -> {:error, :not_found}
      item -> delete_item(item)
    end
  end

  @doc """
  Updates notes for a watchlist item.

  ## Examples

      iex> update_notes(item, "Updated notes...")
      {:ok, %Item{}}

  """
  def update_notes(%Item{} = item, notes) do
    update_item(item, %{notes: notes})
  end

  @doc """
  Gets all symbols in a user's watchlist.

  ## Examples

      iex> get_user_symbols(user_id)
      ["AAPL", "MSFT", "GOOGL"]

  """
  def get_user_symbols(user_id) do
    Item
    |> where([i], i.user_id == ^user_id)
    |> select([i], i.symbol)
    |> order_by([i], desc: i.added_at)
    |> Repo.all()
  end

  @doc """
  Counts the number of items in a user's watchlist.

  ## Examples

      iex> count_user_items(user_id)
      5

  """
  def count_user_items(user_id) do
    Item
    |> where([i], i.user_id == ^user_id)
    |> Repo.aggregate(:count)
  end

  @doc """
  Searches watchlist items by symbol or notes.

  ## Examples

      iex> search_items(user_id, "tech")
      [%Item{}, ...]

  """
  def search_items(user_id, keyword) do
    search_pattern = "%#{keyword}%"

    Item
    |> where([i], i.user_id == ^user_id)
    |> where([i], ilike(i.symbol, ^search_pattern) or ilike(i.notes, ^search_pattern))
    |> order_by([i], desc: i.added_at)
    |> Repo.all()
  end
end
