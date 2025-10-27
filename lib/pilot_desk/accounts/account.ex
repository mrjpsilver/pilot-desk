defmodule PilotDesk.Accounts.Account do
  use Ecto.Schema
  import Ecto.Changeset

  schema "accounts" do
    field :account_type, :string
    field :balance, :decimal
    field :buying_power, :decimal
    field :equity, :decimal
    field :active, :boolean, default: false
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(account, attrs) do
    account
    |> cast(attrs, [:account_type, :balance, :buying_power, :equity, :active, :user_id])
    |> validate_required([:account_type, :balance, :buying_power, :equity, :active, :user_id])
  end
end
