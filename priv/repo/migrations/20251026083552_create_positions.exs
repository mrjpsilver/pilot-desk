defmodule PilotDesk.Repo.Migrations.CreatePositions do
  use Ecto.Migration

  def change do
    create table(:positions) do
      add :symbol, :string
      add :quantity, :decimal
      add :entry_price, :decimal
      add :current_price, :decimal
      add :entry_time, :utc_datetime
      add :exit_time, :utc_datetime
      add :exit_price, :decimal
      add :status, :string
      add :unrealized_pnl, :decimal
      add :realized_pnl, :decimal
      add :account_id, references(:accounts, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:positions, [:account_id])
  end
end
