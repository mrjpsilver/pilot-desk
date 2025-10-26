defmodule PilotDesk.Watchlist.Item do
  use Ecto.Schema
  import Ecto.Changeset

  schema "watchlist_items" do
    field :symbol, :string
    field :notes, :string
    field :added_at, :utc_datetime
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(item, attrs) do
    item
    |> cast(attrs, [:symbol, :notes, :added_at])
    |> validate_required([:symbol, :notes, :added_at])
  end
end
