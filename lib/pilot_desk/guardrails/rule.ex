defmodule PilotDesk.Guardrails.Rule do
  use Ecto.Schema
  import Ecto.Changeset

  schema "guardrail_rules" do
    field :rule_type, :string
    field :parameters, :map
    field :active, :boolean, default: false
    field :priority, :integer
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(rule, attrs) do
    rule
    |> cast(attrs, [:rule_type, :parameters, :active, :priority, :user_id])
    |> validate_required([:rule_type, :active, :priority, :user_id])
  end
end
