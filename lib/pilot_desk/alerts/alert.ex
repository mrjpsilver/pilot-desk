defmodule PilotDesk.Alerts.Alert do
  use Ecto.Schema
  import Ecto.Changeset

  schema "alerts" do
    field :symbol, :string
    field :alert_type, :string
    field :condition, :string
    field :target_price, :decimal
    field :triggered_at, :utc_datetime
    field :active, :boolean, default: false
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(alert, attrs) do
    alert
    |> cast(attrs, [:symbol, :alert_type, :condition, :target_price, :triggered_at, :active, :user_id])
    |> validate_required([
      :symbol,
      :alert_type,
      :condition,
      :target_price,
      :active,
      :user_id
    ])
  end
end
