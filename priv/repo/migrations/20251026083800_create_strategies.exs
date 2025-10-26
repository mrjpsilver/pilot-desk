defmodule PilotDesk.Repo.Migrations.CreateStrategies do
  use Ecto.Migration

  def change do
    create table(:strategies) do
      add :name, :string
      add :description, :text
      add :rules_config, :map
      add :active, :boolean, default: false, null: false
      add :backtest_results, :map
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:strategies, [:user_id])
  end
end
