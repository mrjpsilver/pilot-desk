defmodule PilotDesk.Signals.SignalEvaluation do
  use Ecto.Schema
  import Ecto.Changeset

  schema "signal_evaluations" do
    field :decision, :string
    field :notes, :string
    field :evaluated_at, :utc_datetime
    field :signal_id, :id
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(signal_evaluation, attrs) do
    signal_evaluation
    |> cast(attrs, [:decision, :notes, :evaluated_at, :signal_id, :user_id])
    |> validate_required([:decision, :evaluated_at, :signal_id, :user_id])
  end
end
