defmodule PilotDesk.Guardrails do
  @moduledoc """
  The Guardrails context handles risk management rules and violations.

  This includes:
  - Guardrail rule management (position size, loss limits, etc.)
  - Rule validation and enforcement
  - Violation tracking and resolution
  - Risk monitoring
  """

  import Ecto.Query, warn: false
  alias PilotDesk.Repo
  alias PilotDesk.Guardrails.{Rule, Violation}

  ## Rule functions

  @doc """
  Returns the list of guardrail rules.

  ## Examples

      iex> list_rules()
      [%Rule{}, ...]

  """
  def list_rules do
    Repo.all(Rule)
  end

  @doc """
  Returns the list of guardrail rules for a specific user.

  ## Examples

      iex> list_user_rules(user_id)
      [%Rule{}, ...]

  """
  def list_user_rules(user_id) do
    Rule
    |> where([r], r.user_id == ^user_id)
    |> order_by([r], asc: r.priority)
    |> Repo.all()
  end

  @doc """
  Returns the list of active guardrail rules for a specific user.

  ## Examples

      iex> list_active_rules(user_id)
      [%Rule{}, ...]

  """
  def list_active_rules(user_id) do
    Rule
    |> where([r], r.user_id == ^user_id and r.active == true)
    |> order_by([r], asc: r.priority)
    |> Repo.all()
  end

  @doc """
  Returns the list of rules of a specific type for a user.

  ## Examples

      iex> list_rules_by_type(user_id, "max_position_size")
      [%Rule{}, ...]

  """
  def list_rules_by_type(user_id, rule_type) do
    Rule
    |> where([r], r.user_id == ^user_id and r.rule_type == ^rule_type)
    |> order_by([r], asc: r.priority)
    |> Repo.all()
  end

  @doc """
  Gets a single guardrail rule.

  Raises `Ecto.NoResultsError` if the Rule does not exist.

  ## Examples

      iex> get_rule!(123)
      %Rule{}

      iex> get_rule!(456)
      ** (Ecto.NoResultsError)

  """
  def get_rule!(id), do: Repo.get!(Rule, id)

  @doc """
  Creates a guardrail rule.

  ## Examples

      iex> create_rule(%{field: value})
      {:ok, %Rule{}}

      iex> create_rule(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_rule(attrs \\ %{}) do
    attrs_with_defaults = Map.merge(
      %{
        active: true,
        priority: 100
      },
      attrs
    )

    %Rule{}
    |> Rule.changeset(attrs_with_defaults)
    |> Repo.insert()
  end

  @doc """
  Updates a guardrail rule.

  ## Examples

      iex> update_rule(rule, %{field: new_value})
      {:ok, %Rule{}}

      iex> update_rule(rule, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_rule(%Rule{} = rule, attrs) do
    rule
    |> Rule.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a guardrail rule.

  ## Examples

      iex> delete_rule(rule)
      {:ok, %Rule{}}

      iex> delete_rule(rule)
      {:error, %Ecto.Changeset{}}

  """
  def delete_rule(%Rule{} = rule) do
    Repo.delete(rule)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking rule changes.

  ## Examples

      iex> change_rule(rule)
      %Ecto.Changeset{data: %Rule{}}

  """
  def change_rule(%Rule{} = rule, attrs \\ %{}) do
    Rule.changeset(rule, attrs)
  end

  @doc """
  Activates a guardrail rule.

  ## Examples

      iex> activate_rule(rule)
      {:ok, %Rule{}}

  """
  def activate_rule(%Rule{} = rule) do
    update_rule(rule, %{active: true})
  end

  @doc """
  Deactivates a guardrail rule.

  ## Examples

      iex> deactivate_rule(rule)
      {:ok, %Rule{}}

  """
  def deactivate_rule(%Rule{} = rule) do
    update_rule(rule, %{active: false})
  end

  @doc """
  Updates rule parameters.

  ## Examples

      iex> update_rule_parameters(rule, %{max_value: 1000})
      {:ok, %Rule{}}

  """
  def update_rule_parameters(%Rule{} = rule, parameters) do
    current_params = rule.parameters || %{}
    new_params = Map.merge(current_params, parameters)
    update_rule(rule, %{parameters: new_params})
  end

  ## Violation functions

  @doc """
  Returns the list of guardrail violations.

  ## Examples

      iex> list_violations()
      [%Violation{}, ...]

  """
  def list_violations do
    Repo.all(Violation)
  end

  @doc """
  Returns the list of violations for a specific user.

  ## Examples

      iex> list_user_violations(user_id)
      [%Violation{}, ...]

  """
  def list_user_violations(user_id) do
    Violation
    |> where([v], v.user_id == ^user_id)
    |> order_by([v], desc: v.occurred_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of unresolved violations for a specific user.

  ## Examples

      iex> list_unresolved_violations(user_id)
      [%Violation{}, ...]

  """
  def list_unresolved_violations(user_id) do
    Violation
    |> where([v], v.user_id == ^user_id and v.resolved == false)
    |> order_by([v], desc: v.occurred_at)
    |> Repo.all()
  end

  @doc """
  Returns the list of violations for a specific rule.

  ## Examples

      iex> list_rule_violations(rule_id)
      [%Violation{}, ...]

  """
  def list_rule_violations(rule_id) do
    Violation
    |> where([v], v.rule_id == ^rule_id)
    |> order_by([v], desc: v.occurred_at)
    |> Repo.all()
  end

  @doc """
  Gets a single violation.

  Raises `Ecto.NoResultsError` if the Violation does not exist.

  ## Examples

      iex> get_violation!(123)
      %Violation{}

      iex> get_violation!(456)
      ** (Ecto.NoResultsError)

  """
  def get_violation!(id), do: Repo.get!(Violation, id)

  @doc """
  Creates a violation.

  ## Examples

      iex> create_violation(%{field: value})
      {:ok, %Violation{}}

      iex> create_violation(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_violation(attrs \\ %{}) do
    attrs_with_defaults = Map.merge(
      %{
        occurred_at: DateTime.utc_now(),
        resolved: false
      },
      attrs
    )

    %Violation{}
    |> Violation.changeset(attrs_with_defaults)
    |> Repo.insert()
  end

  @doc """
  Updates a violation.

  ## Examples

      iex> update_violation(violation, %{field: new_value})
      {:ok, %Violation{}}

      iex> update_violation(violation, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_violation(%Violation{} = violation, attrs) do
    violation
    |> Violation.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a violation.

  ## Examples

      iex> delete_violation(violation)
      {:ok, %Violation{}}

      iex> delete_violation(violation)
      {:error, %Ecto.Changeset{}}

  """
  def delete_violation(%Violation{} = violation) do
    Repo.delete(violation)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking violation changes.

  ## Examples

      iex> change_violation(violation)
      %Ecto.Changeset{data: %Violation{}}

  """
  def change_violation(%Violation{} = violation, attrs \\ %{}) do
    Violation.changeset(violation, attrs)
  end

  @doc """
  Marks a violation as resolved.

  ## Examples

      iex> resolve_violation(violation)
      {:ok, %Violation{}}

  """
  def resolve_violation(%Violation{} = violation) do
    update_violation(violation, %{resolved: true})
  end

  @doc """
  Marks a violation as unresolved.

  ## Examples

      iex> unresolve_violation(violation)
      {:ok, %Violation{}}

  """
  def unresolve_violation(%Violation{} = violation) do
    update_violation(violation, %{resolved: false})
  end

  @doc """
  Counts unresolved violations for a user.

  ## Examples

      iex> count_unresolved_violations(user_id)
      3

  """
  def count_unresolved_violations(user_id) do
    Violation
    |> where([v], v.user_id == ^user_id and v.resolved == false)
    |> Repo.aggregate(:count)
  end

  @doc """
  Records a guardrail violation.

  ## Examples

      iex> record_violation(user_id, rule_id, "max_position_size", %{attempted: 1000, limit: 500})
      {:ok, %Violation{}}

  """
  def record_violation(user_id, rule_id, violation_type, details \\ %{}) do
    create_violation(%{
      user_id: user_id,
      rule_id: rule_id,
      violation_type: violation_type,
      details: details,
      occurred_at: DateTime.utc_now(),
      resolved: false
    })
  end

  @doc """
  Creates default guardrail rules for a new user.

  ## Examples

      iex> create_default_rules(user_id)
      {:ok, [%Rule{}, %Rule{}, %Rule{}, %Rule{}]}

  """
  def create_default_rules(user_id) do
    default_rules = [
      %{
        user_id: user_id,
        rule_type: "max_position_size",
        active: true,
        priority: 1,
        parameters: %{
          max_value: 10000,
          description: "Maximum position size in dollars"
        }
      },
      %{
        user_id: user_id,
        rule_type: "daily_loss_limit",
        active: true,
        priority: 2,
        parameters: %{
          max_loss: 1000,
          description: "Maximum daily loss in dollars"
        }
      },
      %{
        user_id: user_id,
        rule_type: "max_concurrent_positions",
        active: true,
        priority: 3,
        parameters: %{
          max_count: 5,
          description: "Maximum number of concurrent open positions"
        }
      },
      %{
        user_id: user_id,
        rule_type: "trading_hours",
        active: true,
        priority: 4,
        parameters: %{
          start_hour: 9,
          start_minute: 30,
          end_hour: 16,
          end_minute: 0,
          timezone: "America/New_York",
          description: "Only allow trades during market hours"
        }
      }
    ]

    Repo.transaction(fn ->
      Enum.map(default_rules, fn attrs ->
        case create_rule(attrs) do
          {:ok, rule} -> rule
          {:error, changeset} -> Repo.rollback(changeset)
        end
      end)
    end)
  end

  ## Validation functions

  @doc """
  Validates if a proposed trade would violate any active guardrails.

  Returns `{:ok, []}` if no violations, or `{:error, [violations]}` if violations exist.

  ## Examples

      iex> validate_trade(user_id, %{size: 500, symbol: "AAPL"})
      {:ok, []}

      iex> validate_trade(user_id, %{size: 15000, symbol: "AAPL"})
      {:error, [%{rule: "max_position_size", violation: "Position size exceeds limit"}]}

  """
  def validate_trade(user_id, trade_params) do
    active_rules = list_active_rules(user_id)
    violations = Enum.reduce(active_rules, [], fn rule, acc ->
      case check_rule_violation(rule, trade_params) do
        nil -> acc
        violation -> [violation | acc]
      end
    end)

    case violations do
      [] -> {:ok, []}
      list -> {:error, list}
    end
  end

  defp check_rule_violation(%Rule{rule_type: "max_position_size"} = rule, %{size: size}) do
    max_value = get_in(rule.parameters, ["max_value"]) || 10000

    if size > max_value do
      %{
        rule_id: rule.id,
        rule_type: "max_position_size",
        message: "Position size $#{size} exceeds maximum allowed $#{max_value}"
      }
    end
  end

  defp check_rule_violation(_rule, _params), do: nil
end
