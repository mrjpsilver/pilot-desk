defmodule PilotDesk.Trading.Trade do
  use Ecto.Schema
  import Ecto.Changeset

  schema "trades" do
    field :symbol, :string
    field :side, :string
    field :quantity, :decimal
    field :price, :decimal
    field :executed_at, :utc_datetime
    field :commission, :decimal
    field :order_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(trade, attrs) do
    trade
    |> cast(attrs, [:symbol, :side, :quantity, :price, :executed_at, :commission])
    |> validate_required([:symbol, :side, :quantity, :price, :executed_at, :commission])
  end
end
