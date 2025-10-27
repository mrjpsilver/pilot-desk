 PilotDesk Implementation Plan

  Phase 0: Project Foundation & Setup

  0.1 Initialize Phoenix Project

  - Create new Phoenix LiveView project with PostgreSQL
  - Set up basic project structure with contexts
  - Configure TailwindCSS for styling
  - Set up testing framework (ExUnit)
  - Initialize git repository
  - Create basic README documenting the three modes

  0.2 Domain Modeling

  - Define core domain entities:
    - User/Trader: accounts, preferences, risk profiles
    - Position: open/closed positions, entry/exit prices
    - Signal: trading signals/alerts with confidence scores
    - Trade: executed trades (sandbox/simulation/live)
    - Journal: trade journals, notes, reflections
    - Strategy: trading algorithms and rules
    - Watchlist: symbols being monitored
    - Alert: price alerts, technical indicators
    - Guardrail: risk limits, position sizing rules

  ---
  Phase 1: UI Mockups & Navigation (Weeks 1-2)

  1.1 Core Layout & Navigation

  - Create main LiveView layout with mode switcher
  (Sandbox/Simulation/Live)
  - Build navigation sidebar:
    - Dashboard
    - Watchlist
    - Signals
    - Positions
    - Journal
    - Strategies
    - Settings
  - Add visual indicators for current mode (color coding: green=sandbox,
  blue=simulation, red=live)
  - Implement mode confirmation dialogs (especially for Live mode)

  1.2 Dashboard Mock

  - Create dashboard LiveView with mock data:
    - Portfolio summary (buying power, equity, P&L)
    - Recent trades table
    - Active positions cards
    - Top signals/alerts feed
    - Performance charts (daily P&L, win rate)
  - Use hardcoded sample data to demonstrate layout

  1.3 Watchlist UI

  - Symbol search interface (mock autocomplete)
  - Watchlist table with columns:
    - Symbol, Price, Change %, Volume
    - Add/remove actions
    - Quick trade buttons
  - Real-time price updates (mock with random data)
  - Chart preview on hover/click

  1.4 Signals & Alerts UI

  - Signal feed with cards showing:
    - Symbol, strategy name, signal type (buy/sell)
    - Confidence score, price target, stop loss
    - Time generated, expiration
    - "Review" and "Execute" buttons
  - Filter controls (strategy, symbol, time range)
  - Signal detail modal with full reasoning

  1.5 Positions UI

  - Active positions table:
    - Symbol, quantity, entry price, current price
    - Unrealized P&L, % gain/loss
    - Actions: adjust stop-loss, take profit, close
  - Closed positions table with filters
  - Position detail view with entry/exit analysis

  1.6 Journal UI

  - Trade journal entries with:
    - Date/time, symbol, strategy
    - Pre-trade plan, execution notes, post-trade review
    - Emotional state tracking
    - Screenshots/charts attachment area
  - Calendar view of trading days
  - Search and tag functionality

  1.7 Strategies UI

  - Strategy list (active/inactive)
  - Strategy builder form:
    - Entry conditions (technical indicators, patterns)
    - Exit conditions (take profit, stop loss)
    - Position sizing rules
    - Time restrictions
  - Backtest results visualization (mock data)

  1.8 Settings UI

  - User profile
  - Risk management settings:
    - Max position size, daily loss limit
    - Max concurrent positions
    - Allowed symbols/sectors
  - Notification preferences
  - API key management (placeholder for Alpaca)

  ---
  Phase 2: Mock API & Data Layer (Weeks 3-4)

  2.1 Create Mock Market Data GenServer

  - Build MarketData.MockServer GenServer that:
    - Broadcasts price updates every second
    - Generates realistic OHLCV bars
    - Simulates market hours
    - Provides historical data on demand
  - Wire to LiveViews via PubSub

  2.2 Database Schema & Contexts

  Create Ecto schemas and contexts:

  Accounts Context:
  - Users table (email, risk_profile, settings)
  - Accounts table (mode-specific: sandbox_account, sim_account,
  live_account)
  - Account balances, buying power

  Trading Context:
  - Positions (symbol, quantity, entry_price, entry_time, exit_price,
  exit_time, status, account_ref)
  - Trades (executions with fill details)
  - Orders (pending/filled/cancelled)

  Signals Context:
  - Signals (symbol, strategy, type, confidence, price_target, stop_loss,
  generated_at, expires_at, status)
  - Signal evaluations (human approval/rejection notes)

  Strategies Context:
  - Strategies (name, description, rules_config, active, backtest_results)
  - Strategy conditions (technical indicators, entry/exit rules)

  Journal Context:
  - Journal entries (date, symbol, trade_ref, pre_trade_plan,
  execution_notes, post_trade_review, tags)

  2.3 Mock Order Execution

  - Build OrderExecution.MockBroker module:
    - Accepts market/limit orders
    - Simulates fill latency
    - Returns mock execution reports
    - Updates positions and account balance
  - Different behavior per mode (instant in sandbox, more realistic in
  simulation)

  2.4 Seed Data

  - Create seeds.exs with:
    - Sample user with all three account types
    - Historical positions (wins/losses)
    - Sample journal entries
    - Pre-configured strategies
    - Active watchlist

  ---
  Phase 3: Core Trading Workflows (Weeks 5-6)

  3.1 Manual Trade Execution

  - Build trade form component:
    - Symbol selection, order type (market/limit)
    - Quantity input with position sizing calculator
    - Preview showing buying power impact
    - Risk/reward calculator
  - Implement order submission flow:
    - Validation against guardrails
    - Confirmation dialog (especially for Live mode)
    - Order broadcast to mock broker
    - Real-time status updates
  - Show order in positions table
  - Create journal entry template on execution

  3.2 Position Management

  - Close position workflow
  - Adjust stop-loss/take-profit
  - Partial position close
  - Roll position (scale in/out)
  - All actions respect mode-specific confirmations

  3.3 Guardrails Engine

  - Build Guardrails.Validator module:
    - Max position size check
    - Daily loss limit check
    - Concurrent positions limit
    - Symbol whitelist/blacklist
    - Time-of-day restrictions
  - Display violations clearly in UI
  - Allow override in Sandbox, require approval in Simulation, strict in
  Live

  3.4 Mode Switching

  - Implement mode switch with confirmation
  - Clear separation of account balances
  - Visual mode indicator always visible
  - Prevent accidental Live mode activation (require password/2FA
  placeholder)

  ---
  Phase 4: Signal Generation & Strategy Engine (Weeks 7-8)

  4.1 Technical Indicators Library

  - Implement common indicators:
    - Moving averages (SMA, EMA)
    - RSI, MACD, Bollinger Bands
    - Volume analysis
    - Support/resistance detection
  - Use mock price data for calculations

  4.2 Strategy Rules Engine

  - Build strategy evaluation engine:
    - Parse strategy conditions from config
    - Evaluate against current market data
    - Generate signals when conditions met
    - Score signal confidence
  - Create sample strategies:
    - "EMA Crossover"
    - "RSI Oversold/Overbought"
    - "Breakout with Volume"

  4.3 Signal Generation Process

  - Background task (GenServer) that:
    - Monitors watchlist symbols
    - Evaluates active strategies
    - Generates signals
    - Broadcasts to signal feed
  - Signal expiration handling
  - Prevent duplicate signals

  4.4 Human-in-the-Loop Signal Review

  - Signal review modal:
    - Show all signal details
    - Display current chart
    - Pre-fill trade form
    - "Approve & Execute", "Reject", "Snooze" actions
  - Track signal outcomes (approved/rejected/expired)
  - Learn from user preferences (future ML placeholder)

  ---
  Phase 5: Journaling & Learning Features (Weeks 9-10)

  5.1 Trade Journaling

  - Auto-create journal entry on trade execution:
    - Pre-populated with strategy, signal details
    - Prompt for pre-trade plan if not filled
  - Post-trade review prompts:
    - What went well?
    - What could improve?
    - Emotional state during trade
  - Rich text editor for notes
  - Tag system for categorization

  5.2 Performance Analytics

  - Portfolio performance charts:
    - Equity curve over time
    - Win rate by strategy
    - P&L distribution
    - Best/worst trades
  - Compare Sandbox vs Simulation performance
  - Identify patterns in wins/losses

  5.3 Learning Modules

  - Educational content sections:
    - Risk management principles
    - Technical analysis basics
    - Common day trading mistakes
  - Quiz/checkpoints before enabling Live mode
  - Track learning progress

  5.4 Trade Replay

  - Replay historical trades with price action
  - Highlight entry/exit points
  - Show what indicators looked like
  - Compare planned vs actual execution

  ---
  Phase 6: Simulation Mode Intelligence (Weeks 11-12)

  6.1 Auto-Execution in Simulation

  - Automated signal execution based on:
    - Signal confidence threshold
    - Strategy performance history
    - Available buying power
  - Respect all guardrails
  - Generate journal entries automatically

  6.2 Simulation Realism

  - Add realistic order fills:
    - Slippage simulation
    - Partial fills
    - Order rejection scenarios
  - Simulate market impact for larger positions
  - Random latency in executions

  6.3 Backtesting Engine

  - Run strategies against historical data (mock)
  - Generate backtest reports:
    - Total return, Sharpe ratio, max drawdown
    - Win rate, average win/loss
    - Trade distribution
  - Parameter optimization interface

  6.4 Strategy Comparison

  - A/B test strategies in parallel
  - Compare performance metrics side-by-side
  - Promote best performers to Live (with approval)

  ---
  Phase 7: Alpaca Integration Preparation (Weeks 13-14)

  7.1 Alpaca API Client Module

  - Create Alpaca.Client with functions for:
    - Account info
    - Market data (quotes, bars, trades)
    - Orders (submit, cancel, list)
    - Positions
    - Assets (list tradable symbols)
  - Use HTTPoison or Tesla for HTTP client
  - Handle authentication (API keys)
  - Error handling and retry logic

  7.2 Configuration Management

  - Store API keys securely (runtime.exs, env vars)
  - Separate keys for paper trading vs live
  - Key validation on app startup

  7.3 Alpaca Market Data Integration

  - Replace mock market data with Alpaca:
    - Real-time quotes via WebSocket
    - Historical bars via REST API
    - Market status checking
  - Keep mock as fallback for testing

  7.4 Alpaca Order Execution

  - Replace mock broker with Alpaca:
    - Map internal orders to Alpaca format
    - Handle order lifecycle (pending → filled → closed)
    - Process Alpaca order updates
    - Sync positions from Alpaca
  - Keep mock for Sandbox mode

  7.5 Mode-Specific Alpaca Usage

  - Sandbox Mode: Use mock data only (no Alpaca)
  - Simulation Mode: Use Alpaca paper trading API
  - Live Mode: Use Alpaca live trading API
  - Clear visual indicators of API being used

  ---
  Phase 8: Live Mode Safeguards (Weeks 15-16)

  8.1 Live Mode Enablement

  - Multi-step activation process:
    - Complete learning modules
    - Achieve milestones in Simulation
    - Accept risk disclosure
    - Set initial guardrails
    - Enable 2FA (placeholder)

  8.2 Enhanced Confirmations

  - Every Live trade requires:
    - Password re-entry or 2FA
    - Explicit confirmation dialog
    - Review of all order details
    - Acknowledgment of risk

  8.3 Circuit Breakers

  - Auto-pause Live trading if:
    - Daily loss limit hit
    - Too many consecutive losses
    - Unusual market conditions detected
    - System errors occur
  - Require manual re-enable with review

  8.4 Audit Trail

  - Log all Live mode actions:
    - Trades, approvals, overrides
    - Mode switches
    - Guardrail changes
  - Immutable audit log
  - Export capability

  ---
  Phase 9: Real-Time Features & Polish (Weeks 17-18)

  9.1 WebSocket Optimizations

  - Efficient PubSub for price updates
  - Throttle updates to prevent UI overload
  - Reconnection logic
  - User-specific channels

  9.2 Notifications

  - In-app notifications:
    - New signals generated
    - Positions hit stop-loss/take-profit
    - Guardrail violations
    - Trade executions
  - Email notifications (optional)
  - Browser push notifications

  9.3 Mobile Responsive Design

  - Optimize all views for mobile
  - Touch-friendly trade execution
  - Mobile-specific navigation

  9.4 Performance Optimization

  - Database query optimization
  - Implement caching where appropriate
  - Lazy loading for charts
  - Pagination for large tables

  ---
  Phase 10: Testing & Deployment (Weeks 19-20)

  10.1 Comprehensive Testing

  - Unit tests for all contexts
  - Integration tests for trading workflows
  - LiveView tests for UI interactions
  - Test all three modes thoroughly
  - Test Alpaca integration with paper account
  - Load testing for concurrent users

  10.2 Security Hardening

  - Security audit of Live mode
  - API key encryption at rest
  - Rate limiting on trading actions
  - CSRF protection verification
  - Input validation on all forms

  10.3 Documentation

  - User guide for each mode
  - API documentation
  - Deployment guide
  - Runbook for common issues

  10.4 Deployment

  - Set up production environment
  - Configure monitoring (AppSignal/Sentry)
  - Database backups
  - Deploy to hosting (Fly.io/Render/AWS)
  - Staged rollout (beta users first)

  ---
  Key Architecture Principles

  Contexts:
  - Accounts - user accounts, balances, preferences
  - Trading - positions, orders, executions
  - Signals - signal generation and evaluation
  - Strategies - strategy management and backtesting
  - Journal - trade journaling and notes
  - Guardrails - risk management rules
  - MarketData - price data (mock and Alpaca)
  - Notifications - alerts and notifications

  GenServers:
  - MarketData.Server - manage market data streams
  - SignalGenerator.Server - continuous signal evaluation
  - StrategyRunner.Server - automated strategy execution
  - Guardrails.Monitor - real-time guardrail checking

  LiveViews:
  - One LiveView per major page (Dashboard, Watchlist, etc.)
  - Shared components for repeated UI elements
  - LiveComponents for complex interactive widgets

  PubSub Topics:
  - market_data:{symbol} - price updates
  - signals:user:{id} - user-specific signals
  - positions:user:{id} - position updates
  - notifications:user:{id} - user notifications

  ---
  Development Workflow Recommendations

  1. Start each phase with UI first - Build the LiveView and components
  with mock data
  2. Then add business logic - Implement contexts and database operations
  3. Test thoroughly - Write tests as you go, especially for trading logic
  4. Document decisions - Keep ADRs (Architecture Decision Records) for
  major choices
  5. Regular demos - Test each phase end-to-end before moving forward

  This plan prioritizes:
  - ✅ Rapid UI iteration without external dependencies
  - ✅ Safe progression from mocked to real data
  - ✅ Clear separation between modes
  - ✅ Human oversight at every critical decision
  - ✅ Learning and improvement through journaling

