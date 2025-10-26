defmodule PilotDesk.Journal.Entry do
  use Ecto.Schema
  import Ecto.Changeset

  schema "journal_entries" do
    field :symbol, :string
    field :entry_date, :date
    field :pre_trade_plan, :string
    field :execution_notes, :string
    field :post_trade_review, :string
    field :emotional_state, :string
    field :tags, {:array, :string}
    field :user_id, :id
    field :trade_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(entry, attrs) do
    entry
    |> cast(attrs, [
      :symbol,
      :entry_date,
      :pre_trade_plan,
      :execution_notes,
      :post_trade_review,
      :emotional_state,
      :tags
    ])
    |> validate_required([
      :symbol,
      :entry_date,
      :pre_trade_plan,
      :execution_notes,
      :post_trade_review,
      :emotional_state,
      :tags
    ])
  end
end
