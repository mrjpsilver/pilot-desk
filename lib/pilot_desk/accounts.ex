defmodule PilotDesk.Accounts do
  @moduledoc """
  The Accounts context handles user accounts and trading account management.

  This includes:
  - User registration and authentication
  - Managing multiple account types (sandbox, simulation, live)
  - Account balance and buying power tracking
  """

  import Ecto.Query, warn: false
  alias PilotDesk.Repo
  alias PilotDesk.Accounts.{User, Account}

  ## User functions

  @doc """
  Returns the list of users.

  ## Examples

      iex> list_users()
      [%User{}, ...]

  """
  def list_users do
    Repo.all(User)
  end

  @doc """
  Gets a single user.

  Raises `Ecto.NoResultsError` if the User does not exist.

  ## Examples

      iex> get_user!(123)
      %User{}

      iex> get_user!(456)
      ** (Ecto.NoResultsError)

  """
  def get_user!(id), do: Repo.get!(User, id)

  @doc """
  Gets a single user by email.

  Returns `nil` if the User does not exist.

  ## Examples

      iex> get_user_by_email("user@example.com")
      %User{}

      iex> get_user_by_email("nonexistent@example.com")
      nil

  """
  def get_user_by_email(email) when is_binary(email) do
    Repo.get_by(User, email: email)
  end

  @doc """
  Creates a user.

  ## Examples

      iex> create_user(%{field: value})
      {:ok, %User{}}

      iex> create_user(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_user(attrs \\ %{}) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a user.

  ## Examples

      iex> update_user(user, %{field: new_value})
      {:ok, %User{}}

      iex> update_user(user, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_user(%User{} = user, attrs) do
    user
    |> User.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a user.

  ## Examples

      iex> delete_user(user)
      {:ok, %User{}}

      iex> delete_user(user)
      {:error, %Ecto.Changeset{}}

  """
  def delete_user(%User{} = user) do
    Repo.delete(user)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking user changes.

  ## Examples

      iex> change_user(user)
      %Ecto.Changeset{data: %User{}}

  """
  def change_user(%User{} = user, attrs \\ %{}) do
    User.changeset(user, attrs)
  end

  @doc """
  Updates user settings.

  ## Examples

      iex> update_user_settings(user, %{theme: "dark"})
      {:ok, %User{}}

  """
  def update_user_settings(%User{} = user, settings) do
    current_settings = user.settings || %{}
    new_settings = Map.merge(current_settings, settings)
    update_user(user, %{settings: new_settings})
  end

  @doc """
  Updates user risk profile.

  ## Examples

      iex> update_risk_profile(user, %{max_position_size: 1000})
      {:ok, %User{}}

  """
  def update_risk_profile(%User{} = user, risk_profile) do
    current_profile = user.risk_profile || %{}
    new_profile = Map.merge(current_profile, risk_profile)
    update_user(user, %{risk_profile: new_profile})
  end

  ## Account functions

  @doc """
  Returns the list of accounts.

  ## Examples

      iex> list_accounts()
      [%Account{}, ...]

  """
  def list_accounts do
    Repo.all(Account)
  end

  @doc """
  Returns the list of accounts for a specific user.

  ## Examples

      iex> list_user_accounts(user_id)
      [%Account{}, ...]

  """
  def list_user_accounts(user_id) do
    Account
    |> where([a], a.user_id == ^user_id)
    |> Repo.all()
  end

  @doc """
  Gets a single account.

  Raises `Ecto.NoResultsError` if the Account does not exist.

  ## Examples

      iex> get_account!(123)
      %Account{}

      iex> get_account!(456)
      ** (Ecto.NoResultsError)

  """
  def get_account!(id), do: Repo.get!(Account, id)

  @doc """
  Gets an account by user_id and account_type.

  Returns `nil` if the Account does not exist.

  ## Examples

      iex> get_user_account(user_id, "sandbox")
      %Account{}

      iex> get_user_account(user_id, "nonexistent")
      nil

  """
  def get_user_account(user_id, account_type) do
    Account
    |> where([a], a.user_id == ^user_id and a.account_type == ^account_type)
    |> Repo.one()
  end

  @doc """
  Gets the active account for a user.

  Returns `nil` if no active account exists.

  ## Examples

      iex> get_active_account(user_id)
      %Account{}

  """
  def get_active_account(user_id) do
    Account
    |> where([a], a.user_id == ^user_id and a.active == true)
    |> Repo.one()
  end

  @doc """
  Creates an account.

  ## Examples

      iex> create_account(%{field: value})
      {:ok, %Account{}}

      iex> create_account(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_account(attrs \\ %{}) do
    %Account{}
    |> Account.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates an account.

  ## Examples

      iex> update_account(account, %{field: new_value})
      {:ok, %Account{}}

      iex> update_account(account, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_account(%Account{} = account, attrs) do
    account
    |> Account.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an account.

  ## Examples

      iex> delete_account(account)
      {:ok, %Account{}}

      iex> delete_account(account)
      {:error, %Ecto.Changeset{}}

  """
  def delete_account(%Account{} = account) do
    Repo.delete(account)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking account changes.

  ## Examples

      iex> change_account(account)
      %Ecto.Changeset{data: %Account{}}

  """
  def change_account(%Account{} = account, attrs \\ %{}) do
    Account.changeset(account, attrs)
  end

  @doc """
  Switches the active account for a user.
  Deactivates all other accounts and activates the specified one.

  ## Examples

      iex> switch_active_account(user_id, account_id)
      {:ok, %Account{}}

  """
  def switch_active_account(user_id, account_id) do
    Repo.transaction(fn ->
      # Deactivate all accounts for this user
      Account
      |> where([a], a.user_id == ^user_id)
      |> Repo.update_all(set: [active: false])

      # Activate the specified account
      account = Repo.get!(Account, account_id)

      case update_account(account, %{active: true}) do
        {:ok, account} -> account
        {:error, changeset} -> Repo.rollback(changeset)
      end
    end)
  end

  @doc """
  Updates account balance.

  ## Examples

      iex> update_balance(account, Decimal.new("10000.00"))
      {:ok, %Account{}}

  """
  def update_balance(%Account{} = account, balance) do
    update_account(account, %{balance: balance})
  end

  @doc """
  Updates account buying power.

  ## Examples

      iex> update_buying_power(account, Decimal.new("10000.00"))
      {:ok, %Account{}}

  """
  def update_buying_power(%Account{} = account, buying_power) do
    update_account(account, %{buying_power: buying_power})
  end

  @doc """
  Updates account equity.

  ## Examples

      iex> update_equity(account, Decimal.new("10000.00"))
      {:ok, %Account{}}

  """
  def update_equity(%Account{} = account, equity) do
    update_account(account, %{equity: equity})
  end

  @doc """
  Updates multiple account financial fields at once.

  ## Examples

      iex> update_account_financials(account, %{
      ...>   balance: Decimal.new("10000.00"),
      ...>   buying_power: Decimal.new("10000.00"),
      ...>   equity: Decimal.new("10000.00")
      ...> })
      {:ok, %Account{}}

  """
  def update_account_financials(%Account{} = account, attrs) do
    account
    |> Account.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Creates default accounts for a new user (sandbox, simulation, live).

  ## Examples

      iex> create_default_accounts(user_id)
      {:ok, [%Account{}, %Account{}, %Account{}]}

  """
  def create_default_accounts(user_id) do
    default_balance = Decimal.new("100000.00")

    accounts = [
      %{
        user_id: user_id,
        account_type: "sandbox",
        balance: default_balance,
        buying_power: default_balance,
        equity: default_balance,
        active: true  # Sandbox is active by default
      },
      %{
        user_id: user_id,
        account_type: "simulation",
        balance: default_balance,
        buying_power: default_balance,
        equity: default_balance,
        active: false
      },
      %{
        user_id: user_id,
        account_type: "live",
        balance: Decimal.new("0"),
        buying_power: Decimal.new("0"),
        equity: Decimal.new("0"),
        active: false
      }
    ]

    Repo.transaction(fn ->
      Enum.map(accounts, fn attrs ->
        case create_account(attrs) do
          {:ok, account} -> account
          {:error, changeset} -> Repo.rollback(changeset)
        end
      end)
    end)
  end
end
