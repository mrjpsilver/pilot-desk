defmodule PilotDesk.Repo.Migrations.CreateGuardrailRules do
  use Ecto.Migration

  def change do
    create table(:guardrail_rules) do
      add :rule_type, :string
      add :parameters, :map
      add :active, :boolean, default: false, null: false
      add :priority, :integer
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:guardrail_rules, [:user_id])
  end
end
