defmodule PilotDesk.Guardrails.Violation do
  use Ecto.Schema
  import Ecto.Changeset

  schema "guardrail_violations" do
    field :violation_type, :string
    field :details, :map
    field :occurred_at, :utc_datetime
    field :resolved, :boolean, default: false
    field :rule_id, :id
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(violation, attrs) do
    violation
    |> cast(attrs, [:violation_type, :details, :occurred_at, :resolved, :rule_id, :user_id])
    |> validate_required([:violation_type, :occurred_at, :resolved, :user_id])
  end
end
