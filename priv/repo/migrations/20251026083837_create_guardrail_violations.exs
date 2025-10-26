defmodule PilotDesk.Repo.Migrations.CreateGuardrailViolations do
  use Ecto.Migration

  def change do
    create table(:guardrail_violations) do
      add :violation_type, :string
      add :details, :map
      add :occurred_at, :utc_datetime
      add :resolved, :boolean, default: false, null: false
      add :rule_id, references(:guardrail_rules, on_delete: :nothing)
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:guardrail_violations, [:rule_id])
    create index(:guardrail_violations, [:user_id])
  end
end
