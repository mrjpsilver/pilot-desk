defmodule PilotDesk.Strategies do
  @moduledoc """
  The Strategies context handles trading strategy management.

  This includes:
  - Strategy CRUD operations
  - Strategy activation/deactivation
  - Rules configuration management
  - Backtest results storage
  """

  import Ecto.Query, warn: false
  alias PilotDesk.Repo
  alias PilotDesk.Strategies.Strategy

  @doc """
  Returns the list of strategies.

  ## Examples

      iex> list_strategies()
      [%Strategy{}, ...]

  """
  def list_strategies do
    Repo.all(Strategy)
  end

  @doc """
  Returns the list of strategies for a specific user.

  ## Examples

      iex> list_user_strategies(user_id)
      [%Strategy{}, ...]

  """
  def list_user_strategies(user_id) do
    Strategy
    |> where([s], s.user_id == ^user_id)
    |> order_by([s], desc: s.updated_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of active strategies.

  ## Examples

      iex> list_active_strategies()
      [%Strategy{}, ...]

  """
  def list_active_strategies do
    Strategy
    |> where([s], s.active == true)
    |> Repo.all()
  end

  @doc """
  Returns the list of active strategies for a specific user.

  ## Examples

      iex> list_user_active_strategies(user_id)
      [%Strategy{}, ...]

  """
  def list_user_active_strategies(user_id) do
    Strategy
    |> where([s], s.user_id == ^user_id and s.active == true)
    |> Repo.all()
  end

  @doc """
  Gets a single strategy.

  Raises `Ecto.NoResultsError` if the Strategy does not exist.

  ## Examples

      iex> get_strategy!(123)
      %Strategy{}

      iex> get_strategy!(456)
      ** (Ecto.NoResultsError)

  """
  def get_strategy!(id), do: Repo.get!(Strategy, id)

  @doc """
  Gets a strategy by name for a specific user.

  Returns `nil` if the Strategy does not exist.

  ## Examples

      iex> get_user_strategy_by_name(user_id, "EMA Crossover")
      %Strategy{}

  """
  def get_user_strategy_by_name(user_id, name) do
    Strategy
    |> where([s], s.user_id == ^user_id and s.name == ^name)
    |> Repo.one()
  end

  @doc """
  Creates a strategy.

  ## Examples

      iex> create_strategy(%{field: value})
      {:ok, %Strategy{}}

      iex> create_strategy(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_strategy(attrs \\ %{}) do
    %Strategy{}
    |> Strategy.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a strategy.

  ## Examples

      iex> update_strategy(strategy, %{field: new_value})
      {:ok, %Strategy{}}

      iex> update_strategy(strategy, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_strategy(%Strategy{} = strategy, attrs) do
    strategy
    |> Strategy.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a strategy.

  ## Examples

      iex> delete_strategy(strategy)
      {:ok, %Strategy{}}

      iex> delete_strategy(strategy)
      {:error, %Ecto.Changeset{}}

  """
  def delete_strategy(%Strategy{} = strategy) do
    Repo.delete(strategy)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking strategy changes.

  ## Examples

      iex> change_strategy(strategy)
      %Ecto.Changeset{data: %Strategy{}}

  """
  def change_strategy(%Strategy{} = strategy, attrs \\ %{}) do
    Strategy.changeset(strategy, attrs)
  end

  @doc """
  Activates a strategy.

  ## Examples

      iex> activate_strategy(strategy)
      {:ok, %Strategy{}}

  """
  def activate_strategy(%Strategy{} = strategy) do
    update_strategy(strategy, %{active: true})
  end

  @doc """
  Deactivates a strategy.

  ## Examples

      iex> deactivate_strategy(strategy)
      {:ok, %Strategy{}}

  """
  def deactivate_strategy(%Strategy{} = strategy) do
    update_strategy(strategy, %{active: false})
  end

  @doc """
  Toggles a strategy's active status.

  ## Examples

      iex> toggle_strategy(strategy)
      {:ok, %Strategy{}}

  """
  def toggle_strategy(%Strategy{} = strategy) do
    update_strategy(strategy, %{active: !strategy.active})
  end

  @doc """
  Updates a strategy's rules configuration.

  ## Examples

      iex> update_rules_config(strategy, %{indicator: "EMA", period: 20})
      {:ok, %Strategy{}}

  """
  def update_rules_config(%Strategy{} = strategy, rules_config) do
    current_config = strategy.rules_config || %{}
    new_config = Map.merge(current_config, rules_config)
    update_strategy(strategy, %{rules_config: new_config})
  end

  @doc """
  Updates a strategy's backtest results.

  ## Examples

      iex> update_backtest_results(strategy, %{total_return: 0.15, sharpe_ratio: 1.5})
      {:ok, %Strategy{}}

  """
  def update_backtest_results(%Strategy{} = strategy, backtest_results) do
    current_results = strategy.backtest_results || %{}
    new_results = Map.merge(current_results, backtest_results)
    update_strategy(strategy, %{backtest_results: new_results})
  end

  @doc """
  Deactivates all strategies for a user.

  ## Examples

      iex> deactivate_all_user_strategies(user_id)
      {5, nil}

  """
  def deactivate_all_user_strategies(user_id) do
    Strategy
    |> where([s], s.user_id == ^user_id)
    |> Repo.update_all(set: [active: false])
  end

  @doc """
  Counts the number of active strategies for a user.

  ## Examples

      iex> count_user_active_strategies(user_id)
      3

  """
  def count_user_active_strategies(user_id) do
    Strategy
    |> where([s], s.user_id == ^user_id and s.active == true)
    |> Repo.aggregate(:count)
  end

  @doc """
  Creates default strategies for a new user.

  ## Examples

      iex> create_default_strategies(user_id)
      {:ok, [%Strategy{}, %Strategy{}, %Strategy{}]}

  """
  def create_default_strategies(user_id) do
    default_strategies = [
      %{
        user_id: user_id,
        name: "EMA Crossover",
        description: "Buy when fast EMA crosses above slow EMA, sell when it crosses below",
        active: false,
        rules_config: %{
          entry: %{
            indicator: "ema_crossover",
            fast_period: 9,
            slow_period: 21
          },
          exit: %{
            stop_loss_pct: 2.0,
            take_profit_pct: 4.0
          }
        }
      },
      %{
        user_id: user_id,
        name: "RSI Oversold/Overbought",
        description: "Buy when RSI is oversold (<30), sell when overbought (>70)",
        active: false,
        rules_config: %{
          entry: %{
            indicator: "rsi",
            period: 14,
            oversold: 30,
            overbought: 70
          },
          exit: %{
            stop_loss_pct: 3.0,
            take_profit_pct: 5.0
          }
        }
      },
      %{
        user_id: user_id,
        name: "Breakout with Volume",
        description: "Buy on breakout above resistance with high volume",
        active: false,
        rules_config: %{
          entry: %{
            indicator: "breakout",
            lookback_period: 20,
            volume_multiplier: 1.5
          },
          exit: %{
            stop_loss_pct: 2.5,
            take_profit_pct: 6.0
          }
        }
      }
    ]

    Repo.transaction(fn ->
      Enum.map(default_strategies, fn attrs ->
        case create_strategy(attrs) do
          {:ok, strategy} -> strategy
          {:error, changeset} -> Repo.rollback(changeset)
        end
      end)
    end)
  end
end
