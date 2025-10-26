defmodule PilotDesk.Repo.Migrations.CreateOrders do
  use Ecto.Migration

  def change do
    create table(:orders) do
      add :symbol, :string
      add :side, :string
      add :order_type, :string
      add :quantity, :decimal
      add :limit_price, :decimal
      add :stop_price, :decimal
      add :status, :string
      add :submitted_at, :utc_datetime
      add :filled_at, :utc_datetime
      add :cancelled_at, :utc_datetime
      add :filled_quantity, :decimal
      add :filled_avg_price, :decimal
      add :account_id, references(:accounts, on_delete: :nothing)
      add :position_id, references(:positions, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:orders, [:account_id])
    create index(:orders, [:position_id])
  end
end
