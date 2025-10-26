defmodule PilotDesk.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :email, :string
    field :name, :string
    field :hashed_password, :string
    field :risk_profile, :map
    field :settings, :map

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :name, :hashed_password, :risk_profile, :settings])
    |> validate_required([:email])
    |> unique_constraint(:email)
  end
end
