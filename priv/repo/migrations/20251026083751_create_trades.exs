defmodule PilotDesk.Repo.Migrations.CreateTrades do
  use Ecto.Migration

  def change do
    create table(:trades) do
      add :symbol, :string
      add :side, :string
      add :quantity, :decimal
      add :price, :decimal
      add :executed_at, :utc_datetime
      add :commission, :decimal
      add :order_id, references(:orders, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:trades, [:order_id])
  end
end
