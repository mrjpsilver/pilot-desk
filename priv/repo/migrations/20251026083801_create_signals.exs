defmodule PilotDesk.Repo.Migrations.CreateSignals do
  use Ecto.Migration

  def change do
    create table(:signals) do
      add :symbol, :string
      add :signal_type, :string
      add :confidence, :decimal
      add :price_target, :decimal
      add :stop_loss, :decimal
      add :generated_at, :utc_datetime
      add :expires_at, :utc_datetime
      add :status, :string
      add :reasoning, :text
      add :strategy_id, references(:strategies, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:signals, [:strategy_id])
  end
end
