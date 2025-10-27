defmodule PilotDesk.Signals do
  @moduledoc """
  The Signals context handles trading signal generation and evaluation.

  This includes:
  - Signal creation and management
  - Signal status tracking (pending, approved, rejected, expired)
  - Human evaluation and decision tracking
  - Signal expiration handling
  """

  import Ecto.Query, warn: false
  alias PilotDesk.Repo
  alias PilotDesk.Signals.{Signal, SignalEvaluation}

  ## Signal functions

  @doc """
  Returns the list of signals.

  ## Examples

      iex> list_signals()
      [%Signal{}, ...]

  """
  def list_signals do
    Repo.all(Signal)
  end

  @doc """
  Returns the list of signals for a specific strategy.

  ## Examples

      iex> list_strategy_signals(strategy_id)
      [%Signal{}, ...]

  """
  def list_strategy_signals(strategy_id) do
    Signal
    |> where([s], s.strategy_id == ^strategy_id)
    |> order_by([s], desc: s.generated_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of active (pending) signals.

  ## Examples

      iex> list_active_signals()
      [%Signal{}, ...]

  """
  def list_active_signals do
    now = DateTime.utc_now()

    Signal
    |> where([s], s.status == "pending" and s.expires_at > ^now)
    |> order_by([s], desc: s.confidence)
    |> Repo.all()
  end

  @doc """
  Returns the list of active signals for a specific strategy.

  ## Examples

      iex> list_active_strategy_signals(strategy_id)
      [%Signal{}, ...]

  """
  def list_active_strategy_signals(strategy_id) do
    now = DateTime.utc_now()

    Signal
    |> where([s], s.strategy_id == ^strategy_id and s.status == "pending" and s.expires_at > ^now)
    |> order_by([s], desc: s.confidence)
    |> Repo.all()
  end

  @doc """
  Returns the list of signals for a specific symbol.

  ## Examples

      iex> list_symbol_signals("AAPL")
      [%Signal{}, ...]

  """
  def list_symbol_signals(symbol) do
    Signal
    |> where([s], s.symbol == ^symbol)
    |> order_by([s], desc: s.generated_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of expired signals that haven't been marked as expired yet.

  ## Examples

      iex> list_expired_signals()
      [%Signal{}, ...]

  """
  def list_expired_signals do
    now = DateTime.utc_now()

    Signal
    |> where([s], s.status == "pending" and s.expires_at <= ^now)
    |> Repo.all()
  end

  @doc """
  Gets a single signal.

  Raises `Ecto.NoResultsError` if the Signal does not exist.

  ## Examples

      iex> get_signal!(123)
      %Signal{}

      iex> get_signal!(456)
      ** (Ecto.NoResultsError)

  """
  def get_signal!(id), do: Repo.get!(Signal, id)

  @doc """
  Creates a signal.

  ## Examples

      iex> create_signal(%{field: value})
      {:ok, %Signal{}}

      iex> create_signal(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_signal(attrs \\ %{}) do
    attrs_with_defaults = Map.merge(
      %{
        status: "pending",
        generated_at: DateTime.utc_now()
      },
      attrs
    )

    %Signal{}
    |> Signal.changeset(attrs_with_defaults)
    |> Repo.insert()
  end

  @doc """
  Updates a signal.

  ## Examples

      iex> update_signal(signal, %{field: new_value})
      {:ok, %Signal{}}

      iex> update_signal(signal, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_signal(%Signal{} = signal, attrs) do
    signal
    |> Signal.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a signal.

  ## Examples

      iex> delete_signal(signal)
      {:ok, %Signal{}}

      iex> delete_signal(signal)
      {:error, %Ecto.Changeset{}}

  """
  def delete_signal(%Signal{} = signal) do
    Repo.delete(signal)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking signal changes.

  ## Examples

      iex> change_signal(signal)
      %Ecto.Changeset{data: %Signal{}}

  """
  def change_signal(%Signal{} = signal, attrs \\ %{}) do
    Signal.changeset(signal, attrs)
  end

  @doc """
  Marks a signal as approved.

  ## Examples

      iex> approve_signal(signal)
      {:ok, %Signal{}}

  """
  def approve_signal(%Signal{} = signal) do
    update_signal(signal, %{status: "approved"})
  end

  @doc """
  Marks a signal as rejected.

  ## Examples

      iex> reject_signal(signal)
      {:ok, %Signal{}}

  """
  def reject_signal(%Signal{} = signal) do
    update_signal(signal, %{status: "rejected"})
  end

  @doc """
  Marks a signal as expired.

  ## Examples

      iex> expire_signal(signal)
      {:ok, %Signal{}}

  """
  def expire_signal(%Signal{} = signal) do
    update_signal(signal, %{status: "expired"})
  end

  @doc """
  Marks a signal as executed.

  ## Examples

      iex> execute_signal(signal)
      {:ok, %Signal{}}

  """
  def execute_signal(%Signal{} = signal) do
    update_signal(signal, %{status: "executed"})
  end

  @doc """
  Expires all pending signals that have passed their expiration time.

  ## Examples

      iex> expire_stale_signals()
      {5, nil}

  """
  def expire_stale_signals do
    now = DateTime.utc_now()

    Signal
    |> where([s], s.status == "pending" and s.expires_at <= ^now)
    |> Repo.update_all(set: [status: "expired"])
  end

  ## SignalEvaluation functions

  @doc """
  Returns the list of signal evaluations.

  ## Examples

      iex> list_signal_evaluations()
      [%SignalEvaluation{}, ...]

  """
  def list_signal_evaluations do
    Repo.all(SignalEvaluation)
  end

  @doc """
  Returns the list of signal evaluations for a specific signal.

  ## Examples

      iex> list_signal_evaluations_for_signal(signal_id)
      [%SignalEvaluation{}, ...]

  """
  def list_signal_evaluations_for_signal(signal_id) do
    SignalEvaluation
    |> where([se], se.signal_id == ^signal_id)
    |> order_by([se], desc: se.evaluated_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of signal evaluations by a specific user.

  ## Examples

      iex> list_user_signal_evaluations(user_id)
      [%SignalEvaluation{}, ...]

  """
  def list_user_signal_evaluations(user_id) do
    SignalEvaluation
    |> where([se], se.user_id == ^user_id)
    |> order_by([se], desc: se.evaluated_at)
    |> Repo.all()
  end

  @doc """
  Gets a single signal evaluation.

  Raises `Ecto.NoResultsError` if the SignalEvaluation does not exist.

  ## Examples

      iex> get_signal_evaluation!(123)
      %SignalEvaluation{}

      iex> get_signal_evaluation!(456)
      ** (Ecto.NoResultsError)

  """
  def get_signal_evaluation!(id), do: Repo.get!(SignalEvaluation, id)

  @doc """
  Gets the evaluation for a specific signal by a specific user.

  Returns `nil` if no evaluation exists.

  ## Examples

      iex> get_signal_evaluation_by_user(signal_id, user_id)
      %SignalEvaluation{}

  """
  def get_signal_evaluation_by_user(signal_id, user_id) do
    SignalEvaluation
    |> where([se], se.signal_id == ^signal_id and se.user_id == ^user_id)
    |> Repo.one()
  end

  @doc """
  Creates a signal evaluation.

  ## Examples

      iex> create_signal_evaluation(%{field: value})
      {:ok, %SignalEvaluation{}}

      iex> create_signal_evaluation(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_signal_evaluation(attrs \\ %{}) do
    attrs_with_defaults = Map.merge(
      %{
        evaluated_at: DateTime.utc_now()
      },
      attrs
    )

    %SignalEvaluation{}
    |> SignalEvaluation.changeset(attrs_with_defaults)
    |> Repo.insert()
  end

  @doc """
  Updates a signal evaluation.

  ## Examples

      iex> update_signal_evaluation(signal_evaluation, %{field: new_value})
      {:ok, %SignalEvaluation{}}

      iex> update_signal_evaluation(signal_evaluation, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_signal_evaluation(%SignalEvaluation{} = signal_evaluation, attrs) do
    signal_evaluation
    |> SignalEvaluation.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a signal evaluation.

  ## Examples

      iex> delete_signal_evaluation(signal_evaluation)
      {:ok, %SignalEvaluation{}}

      iex> delete_signal_evaluation(signal_evaluation)
      {:error, %Ecto.Changeset{}}

  """
  def delete_signal_evaluation(%SignalEvaluation{} = signal_evaluation) do
    Repo.delete(signal_evaluation)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking signal evaluation changes.

  ## Examples

      iex> change_signal_evaluation(signal_evaluation)
      %Ecto.Changeset{data: %SignalEvaluation{}}

  """
  def change_signal_evaluation(%SignalEvaluation{} = signal_evaluation, attrs \\ %{}) do
    SignalEvaluation.changeset(signal_evaluation, attrs)
  end

  @doc """
  Evaluates a signal (creates an evaluation and updates the signal status).

  ## Examples

      iex> evaluate_signal(signal_id, user_id, "approved", "Looks good!")
      {:ok, %{signal: %Signal{}, evaluation: %SignalEvaluation{}}}

  """
  def evaluate_signal(signal_id, user_id, decision, notes \\ "") do
    signal = get_signal!(signal_id)

    Repo.transaction(fn ->
      # Create the evaluation
      evaluation_attrs = %{
        signal_id: signal_id,
        user_id: user_id,
        decision: decision,
        notes: notes,
        evaluated_at: DateTime.utc_now()
      }

      case create_signal_evaluation(evaluation_attrs) do
        {:ok, evaluation} ->
          # Update signal status based on decision
          signal_status = case decision do
            "approved" -> "approved"
            "rejected" -> "rejected"
            _ -> signal.status
          end

          case update_signal(signal, %{status: signal_status}) do
            {:ok, updated_signal} ->
              %{signal: updated_signal, evaluation: evaluation}
            {:error, changeset} ->
              Repo.rollback(changeset)
          end
        {:error, changeset} ->
          Repo.rollback(changeset)
      end
    end)
  end

  ## Statistics and Analytics

  @doc """
  Calculates signal statistics for a strategy.

  Returns a map with counts for each status.

  ## Examples

      iex> get_signal_statistics(strategy_id)
      %{pending: 5, approved: 10, rejected: 3, expired: 2, executed: 8}

  """
  def get_signal_statistics(strategy_id) do
    Signal
    |> where([s], s.strategy_id == ^strategy_id)
    |> group_by([s], s.status)
    |> select([s], {s.status, count(s.id)})
    |> Repo.all()
    |> Enum.into(%{})
  end

  @doc """
  Gets the average confidence for signals of a specific status.

  ## Examples

      iex> get_average_confidence_by_status(strategy_id, "executed")
      Decimal.new("0.85")

  """
  def get_average_confidence_by_status(strategy_id, status) do
    Signal
    |> where([s], s.strategy_id == ^strategy_id and s.status == ^status)
    |> select([s], avg(s.confidence))
    |> Repo.one()
    |> case do
      nil -> Decimal.new("0")
      avg -> avg
    end
  end
end
