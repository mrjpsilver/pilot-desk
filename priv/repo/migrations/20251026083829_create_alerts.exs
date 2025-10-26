defmodule PilotDesk.Repo.Migrations.CreateAlerts do
  use Ecto.Migration

  def change do
    create table(:alerts) do
      add :symbol, :string
      add :alert_type, :string
      add :condition, :string
      add :target_price, :decimal
      add :triggered_at, :utc_datetime
      add :active, :boolean, default: false, null: false
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:alerts, [:user_id])
  end
end
