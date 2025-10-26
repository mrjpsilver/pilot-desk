defmodule PilotDesk.Repo.Migrations.CreateAccounts do
  use Ecto.Migration

  def change do
    create table(:accounts) do
      add :account_type, :string
      add :balance, :decimal
      add :buying_power, :decimal
      add :equity, :decimal
      add :active, :boolean, default: false, null: false
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:accounts, [:user_id])
  end
end
