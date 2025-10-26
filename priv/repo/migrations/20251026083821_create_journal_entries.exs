defmodule PilotDesk.Repo.Migrations.CreateJournalEntries do
  use Ecto.Migration

  def change do
    create table(:journal_entries) do
      add :symbol, :string
      add :entry_date, :date
      add :pre_trade_plan, :text
      add :execution_notes, :text
      add :post_trade_review, :text
      add :emotional_state, :string
      add :tags, {:array, :string}
      add :user_id, references(:users, on_delete: :nothing)
      add :trade_id, references(:trades, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:journal_entries, [:user_id])
    create index(:journal_entries, [:trade_id])
  end
end
