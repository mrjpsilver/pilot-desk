defmodule PilotDesk.Strategies.Strategy do
  use Ecto.Schema
  import Ecto.Changeset

  schema "strategies" do
    field :name, :string
    field :description, :string
    field :rules_config, :map
    field :active, :boolean, default: false
    field :backtest_results, :map
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(strategy, attrs) do
    strategy
    |> cast(attrs, [:name, :description, :rules_config, :active, :backtest_results, :user_id])
    |> validate_required([:name, :description, :active, :user_id])
  end
end
