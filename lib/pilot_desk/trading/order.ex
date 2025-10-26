defmodule PilotDesk.Trading.Order do
  use Ecto.Schema
  import Ecto.Changeset

  schema "orders" do
    field :symbol, :string
    field :side, :string
    field :order_type, :string
    field :quantity, :decimal
    field :limit_price, :decimal
    field :stop_price, :decimal
    field :status, :string
    field :submitted_at, :utc_datetime
    field :filled_at, :utc_datetime
    field :cancelled_at, :utc_datetime
    field :filled_quantity, :decimal
    field :filled_avg_price, :decimal
    field :account_id, :id
    field :position_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(order, attrs) do
    order
    |> cast(attrs, [
      :symbol,
      :side,
      :order_type,
      :quantity,
      :limit_price,
      :stop_price,
      :status,
      :submitted_at,
      :filled_at,
      :cancelled_at,
      :filled_quantity,
      :filled_avg_price
    ])
    |> validate_required([
      :symbol,
      :side,
      :order_type,
      :quantity,
      :limit_price,
      :stop_price,
      :status,
      :submitted_at,
      :filled_at,
      :cancelled_at,
      :filled_quantity,
      :filled_avg_price
    ])
  end
end
