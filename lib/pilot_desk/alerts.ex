defmodule PilotDesk.Alerts do
  @moduledoc """
  The Alerts context handles price alerts and notifications.

  This includes:
  - Creating price alerts with conditions
  - Monitoring alerts for trigger conditions
  - Managing active/triggered alerts
  - Alert history tracking
  """

  import Ecto.Query, warn: false
  alias PilotDesk.Repo
  alias PilotDesk.Alerts.Alert

  @doc """
  Returns the list of alerts.

  ## Examples

      iex> list_alerts()
      [%Alert{}, ...]

  """
  def list_alerts do
    Repo.all(Alert)
  end

  @doc """
  Returns the list of alerts for a specific user.

  ## Examples

      iex> list_user_alerts(user_id)
      [%Alert{}, ...]

  """
  def list_user_alerts(user_id) do
    Alert
    |> where([a], a.user_id == ^user_id)
    |> order_by([a], desc: a.inserted_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of active alerts for a specific user.

  ## Examples

      iex> list_active_alerts(user_id)
      [%Alert{}, ...]

  """
  def list_active_alerts(user_id) do
    Alert
    |> where([a], a.user_id == ^user_id and a.active == true)
    |> order_by([a], desc: a.inserted_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of triggered alerts for a specific user.

  ## Examples

      iex> list_triggered_alerts(user_id)
      [%Alert{}, ...]

  """
  def list_triggered_alerts(user_id) do
    Alert
    |> where([a], a.user_id == ^user_id and not is_nil(a.triggered_at))
    |> order_by([a], desc: a.triggered_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of alerts for a specific symbol.

  ## Examples

      iex> list_symbol_alerts(user_id, "AAPL")
      [%Alert{}, ...]

  """
  def list_symbol_alerts(user_id, symbol) do
    Alert
    |> where([a], a.user_id == ^user_id and a.symbol == ^symbol)
    |> order_by([a], desc: a.inserted_at)
    |> Repo.all()
  end

  @doc """
  Gets a single alert.

  Raises `Ecto.NoResultsError` if the Alert does not exist.

  ## Examples

      iex> get_alert!(123)
      %Alert{}

      iex> get_alert!(456)
      ** (Ecto.NoResultsError)

  """
  def get_alert!(id), do: Repo.get!(Alert, id)

  @doc """
  Creates an alert.

  ## Examples

      iex> create_alert(%{field: value})
      {:ok, %Alert{}}

      iex> create_alert(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_alert(attrs \\ %{}) do
    attrs_with_defaults = Map.merge(
      %{
        active: true
      },
      attrs
    )

    %Alert{}
    |> Alert.changeset(attrs_with_defaults)
    |> Repo.insert()
  end

  @doc """
  Updates an alert.

  ## Examples

      iex> update_alert(alert, %{field: new_value})
      {:ok, %Alert{}}

      iex> update_alert(alert, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_alert(%Alert{} = alert, attrs) do
    alert
    |> Alert.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an alert.

  ## Examples

      iex> delete_alert(alert)
      {:ok, %Alert{}}

      iex> delete_alert(alert)
      {:error, %Ecto.Changeset{}}

  """
  def delete_alert(%Alert{} = alert) do
    Repo.delete(alert)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking alert changes.

  ## Examples

      iex> change_alert(alert)
      %Ecto.Changeset{data: %Alert{}}

  """
  def change_alert(%Alert{} = alert, attrs \\ %{}) do
    Alert.changeset(alert, attrs)
  end

  @doc """
  Activates an alert.

  ## Examples

      iex> activate_alert(alert)
      {:ok, %Alert{}}

  """
  def activate_alert(%Alert{} = alert) do
    update_alert(alert, %{active: true})
  end

  @doc """
  Deactivates an alert.

  ## Examples

      iex> deactivate_alert(alert)
      {:ok, %Alert{}}

  """
  def deactivate_alert(%Alert{} = alert) do
    update_alert(alert, %{active: false})
  end

  @doc """
  Triggers an alert (marks it as triggered and deactivates it).

  ## Examples

      iex> trigger_alert(alert)
      {:ok, %Alert{}}

  """
  def trigger_alert(%Alert{} = alert) do
    update_alert(alert, %{
      triggered_at: DateTime.utc_now(),
      active: false
    })
  end

  @doc """
  Checks if an alert should be triggered based on current price.

  Returns true if the alert condition is met.

  ## Examples

      iex> should_trigger?(alert, Decimal.new("150.00"))
      true

  """
  def should_trigger?(%Alert{} = alert, current_price) do
    case alert.condition do
      "above" -> Decimal.compare(current_price, alert.target_price) == :gt
      "below" -> Decimal.compare(current_price, alert.target_price) == :lt
      "crosses_above" -> Decimal.compare(current_price, alert.target_price) == :gt
      "crosses_below" -> Decimal.compare(current_price, alert.target_price) == :lt
      _ -> false
    end
  end

  @doc """
  Evaluates all active alerts for a user and triggers any that meet their conditions.

  Takes a map of symbol -> current_price pairs.

  ## Examples

      iex> evaluate_alerts(user_id, %{"AAPL" => Decimal.new("150.00")})
      [%Alert{}, ...]

  """
  def evaluate_alerts(user_id, price_map) do
    active_alerts = list_active_alerts(user_id)

    Enum.reduce(active_alerts, [], fn alert, triggered ->
      current_price = Map.get(price_map, alert.symbol)

      if current_price && should_trigger?(alert, current_price) do
        case trigger_alert(alert) do
          {:ok, triggered_alert} -> [triggered_alert | triggered]
          {:error, _} -> triggered
        end
      else
        triggered
      end
    end)
  end

  @doc """
  Creates a price alert for when a symbol crosses above a target price.

  ## Examples

      iex> create_price_alert_above(user_id, "AAPL", Decimal.new("150.00"))
      {:ok, %Alert{}}

  """
  def create_price_alert_above(user_id, symbol, target_price) do
    create_alert(%{
      user_id: user_id,
      symbol: symbol,
      alert_type: "price",
      condition: "above",
      target_price: target_price,
      active: true
    })
  end

  @doc """
  Creates a price alert for when a symbol crosses below a target price.

  ## Examples

      iex> create_price_alert_below(user_id, "AAPL", Decimal.new("140.00"))
      {:ok, %Alert{}}

  """
  def create_price_alert_below(user_id, symbol, target_price) do
    create_alert(%{
      user_id: user_id,
      symbol: symbol,
      alert_type: "price",
      condition: "below",
      target_price: target_price,
      active: true
    })
  end

  @doc """
  Counts the number of active alerts for a user.

  ## Examples

      iex> count_active_alerts(user_id)
      5

  """
  def count_active_alerts(user_id) do
    Alert
    |> where([a], a.user_id == ^user_id and a.active == true)
    |> Repo.aggregate(:count)
  end

  @doc """
  Deletes all triggered alerts for a user.

  ## Examples

      iex> delete_triggered_alerts(user_id)
      {5, nil}

  """
  def delete_triggered_alerts(user_id) do
    Alert
    |> where([a], a.user_id == ^user_id and not is_nil(a.triggered_at))
    |> Repo.delete_all()
  end
end
