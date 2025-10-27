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
    |> cast(attrs, [:symbol, :notes, :added_at, :user_id])
    |> validate_required([:symbol, :added_at, :user_id])
  end
end
