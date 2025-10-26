defmodule PilotDesk.Repo.Migrations.CreateWatchlistItems do
  use Ecto.Migration

  def change do
    create table(:watchlist_items) do
      add :symbol, :string
      add :notes, :text
      add :added_at, :utc_datetime
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:watchlist_items, [:user_id])
  end
end
