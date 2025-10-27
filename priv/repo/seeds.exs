# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     PilotDesk.Repo.insert!(%PilotDesk.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias PilotDesk.Repo
alias PilotDesk.Accounts
alias PilotDesk.Watchlist
alias PilotDesk.Strategies
alias PilotDesk.Guardrails
alias PilotDesk.Trading
alias PilotDesk.Journal

# Clear existing data (in development only)
if Mix.env() == :dev do
  Repo.delete_all(PilotDesk.Journal.Entry)
  Repo.delete_all(PilotDesk.Trading.Trade)
  Repo.delete_all(PilotDesk.Trading.Order)
  Repo.delete_all(PilotDesk.Trading.Position)
  Repo.delete_all(PilotDesk.Signals.SignalEvaluation)
  Repo.delete_all(PilotDesk.Signals.Signal)
  Repo.delete_all(PilotDesk.Strategies.Strategy)
  Repo.delete_all(PilotDesk.Guardrails.Violation)
  Repo.delete_all(PilotDesk.Guardrails.Rule)
  Repo.delete_all(PilotDesk.Alerts.Alert)
  Repo.delete_all(PilotDesk.Watchlist.Item)
  Repo.delete_all(PilotDesk.Accounts.Account)
  Repo.delete_all(PilotDesk.Accounts.User)
end

# Create a demo user
{:ok, user} = Accounts.create_user(%{
  email: "demo@pilotdesk.com",
  name: "Demo Trader",
  hashed_password: "demo_password_hash",
  risk_profile: %{
    risk_tolerance: "moderate",
    max_daily_loss: 1000,
    max_position_size: 10000
  },
  settings: %{
    theme: "dark",
    notifications_enabled: true,
    default_mode: "sandbox"
  }
})

IO.puts("✅ Created demo user: #{user.email}")

# Create default accounts for the user (sandbox, simulation, live)
{:ok, accounts} = Accounts.create_default_accounts(user.id)
[sandbox_account, sim_account, live_account] = accounts

IO.puts("✅ Created 3 accounts:")
IO.puts("   - Sandbox: $#{sandbox_account.balance} (active)")
IO.puts("   - Simulation: $#{sim_account.balance}")
IO.puts("   - Live: $#{live_account.balance}")

# Add watchlist items
watchlist_symbols = [
  {"AAPL", "Apple - Tech leader, watching for breakout"},
  {"MSFT", "Microsoft - Cloud growth story"},
  {"GOOGL", "Google - AI plays"},
  {"TSLA", "Tesla - High volatility, good for day trading"},
  {"NVDA", "NVIDIA - AI chip leader"},
  {"SPY", "S&P 500 ETF - Market benchmark"}
]

Enum.each(watchlist_symbols, fn {symbol, notes} ->
  {:ok, _item} = Watchlist.add_symbol(user.id, symbol, notes)
end)

IO.puts("✅ Added #{length(watchlist_symbols)} symbols to watchlist")

# Create default strategies
{:ok, strategies} = Strategies.create_default_strategies(user.id)

IO.puts("✅ Created #{length(strategies)} default strategies:")
Enum.each(strategies, fn strategy ->
  IO.puts("   - #{strategy.name}")
end)

# Create default guardrail rules
{:ok, rules} = Guardrails.create_default_rules(user.id)

IO.puts("✅ Created #{length(rules)} default guardrail rules:")
Enum.each(rules, fn rule ->
  IO.puts("   - #{rule.rule_type}")
end)

# Create some sample positions (open and closed)
{:ok, _position1} = Trading.create_position(%{
  account_id: sandbox_account.id,
  symbol: "AAPL",
  quantity: Decimal.new("10"),
  entry_price: Decimal.new("150.00"),
  current_price: Decimal.new("155.00"),
  entry_time: DateTime.utc_now() |> DateTime.add(-3600, :second),
  status: "open",
  unrealized_pnl: Decimal.new("50.00"),
  realized_pnl: Decimal.new("0")
})

{:ok, _position2} = Trading.create_position(%{
  account_id: sandbox_account.id,
  symbol: "TSLA",
  quantity: Decimal.new("5"),
  entry_price: Decimal.new("200.00"),
  current_price: Decimal.new("195.00"),
  entry_time: DateTime.utc_now() |> DateTime.add(-7200, :second),
  status: "open",
  unrealized_pnl: Decimal.new("-25.00"),
  realized_pnl: Decimal.new("0")
})

{:ok, _position3} = Trading.create_position(%{
  account_id: sandbox_account.id,
  symbol: "NVDA",
  quantity: Decimal.new("8"),
  entry_price: Decimal.new("500.00"),
  current_price: Decimal.new("500.00"),
  entry_time: DateTime.utc_now() |> DateTime.add(-86400, :second),
  exit_time: DateTime.utc_now() |> DateTime.add(-3600, :second),
  exit_price: Decimal.new("520.00"),
  status: "closed",
  unrealized_pnl: Decimal.new("0"),
  realized_pnl: Decimal.new("160.00")
})

IO.puts("✅ Created 3 sample positions:")
IO.puts("   - AAPL: OPEN (+$50.00)")
IO.puts("   - TSLA: OPEN (-$25.00)")
IO.puts("   - NVDA: CLOSED (+$160.00)")

# Create some journal entries
{:ok, _entry1} = Journal.create_entry(%{
  user_id: user.id,
  symbol: "NVDA",
  entry_date: Date.utc_today() |> Date.add(-1),
  pre_trade_plan: "Looking for breakout above $510 with volume confirmation. Target $520, stop at $495.",
  execution_notes: "Entered at $500 as planned. Volume confirmed the move. Set stop at $495.",
  post_trade_review: "Great trade! Followed the plan perfectly. Exited at $520 target. Stayed disciplined.",
  emotional_state: "confident",
  tags: ["winner", "breakout", "followed-plan"]
})

{:ok, _entry2} = Journal.create_entry(%{
  user_id: user.id,
  symbol: "AAPL",
  entry_date: Date.utc_today(),
  pre_trade_plan: "Support level at $150. Looking for bounce with RSI oversold. Target $155.",
  execution_notes: "Entered at $150.00. Currently holding, showing strength.",
  post_trade_review: "",
  emotional_state: "calm",
  tags: ["in-progress", "support-level"]
})

IO.puts("✅ Created 2 journal entries")

# Create some price alerts
{:ok, _alert1} = Watchlist.add_symbol(user.id, "AAPL", "Tech stock") |> then(fn _ ->
  PilotDesk.Alerts.create_price_alert_above(user.id, "AAPL", Decimal.new("160.00"))
end)

{:ok, _alert2} = PilotDesk.Alerts.create_price_alert_below(user.id, "TSLA", Decimal.new("190.00"))

IO.puts("✅ Created 2 price alerts")

IO.puts("\n🎉 Seed data created successfully!")
IO.puts("\nDemo User Credentials:")
IO.puts("  Email: demo@pilotdesk.com")
IO.puts("  User ID: #{user.id}")
IO.puts("\nYou can now start the server with: mix phx.server")
