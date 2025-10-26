defmodule PilotDesk.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users) do
      add :email, :string
      add :name, :string
      add :hashed_password, :string
      add :risk_profile, :map
      add :settings, :map

      timestamps(type: :utc_datetime)
    end

    create unique_index(:users, [:email])
  end
end
