defmodule PilotDesk.Signals.Signal do
  use Ecto.Schema
  import Ecto.Changeset

  schema "signals" do
    field :symbol, :string
    field :signal_type, :string
    field :confidence, :decimal
    field :price_target, :decimal
    field :stop_loss, :decimal
    field :generated_at, :utc_datetime
    field :expires_at, :utc_datetime
    field :status, :string
    field :reasoning, :string
    field :strategy_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(signal, attrs) do
    signal
    |> cast(attrs, [
      :symbol,
      :signal_type,
      :confidence,
      :price_target,
      :stop_loss,
      :generated_at,
      :expires_at,
      :status,
      :reasoning
    ])
    |> validate_required([
      :symbol,
      :signal_type,
      :confidence,
      :price_target,
      :stop_loss,
      :generated_at,
      :expires_at,
      :status,
      :reasoning
    ])
  end
end
