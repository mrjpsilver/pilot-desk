defmodule PilotDesk.Repo.Migrations.CreateSignalEvaluations do
  use Ecto.Migration

  def change do
    create table(:signal_evaluations) do
      add :decision, :string
      add :notes, :text
      add :evaluated_at, :utc_datetime
      add :signal_id, references(:signals, on_delete: :nothing)
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:signal_evaluations, [:signal_id])
    create index(:signal_evaluations, [:user_id])
  end
end
