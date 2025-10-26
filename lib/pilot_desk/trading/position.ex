defmodule PilotDesk.Trading.Position do
  use Ecto.Schema
  import Ecto.Changeset

  schema "positions" do
    field :symbol, :string
    field :quantity, :decimal
    field :entry_price, :decimal
    field :current_price, :decimal
    field :entry_time, :utc_datetime
    field :exit_time, :utc_datetime
    field :exit_price, :decimal
    field :status, :string
    field :unrealized_pnl, :decimal
    field :realized_pnl, :decimal
    field :account_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(position, attrs) do
    position
    |> cast(attrs, [
      :symbol,
      :quantity,
      :entry_price,
      :current_price,
      :entry_time,
      :exit_time,
      :exit_price,
      :status,
      :unrealized_pnl,
      :realized_pnl
    ])
    |> validate_required([
      :symbol,
      :quantity,
      :entry_price,
      :current_price,
      :entry_time,
      :exit_time,
      :exit_price,
      :status,
      :unrealized_pnl,
      :realized_pnl
    ])
  end
end
