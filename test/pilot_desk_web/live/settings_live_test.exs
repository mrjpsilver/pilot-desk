defmodule PilotDeskWeb.SettingsLiveTest do
  use PilotDeskWeb.ConnCase

  import Phoenix.LiveViewTest

  test "renders settings page", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/settings")

    assert html =~ "Settings"
    assert html =~ "Configure your trading preferences"
  end

  test "shows sidebar navigation", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    assert has_element?(view, "button", "Preferences")
    assert has_element?(view, "button", "Trading")
    assert has_element?(view, "button", "Risk Management")
    assert has_element?(view, "button", "API Configuration")
  end

  test "defaults to preferences section", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    html = render(view)
    assert html =~ "User Preferences"
    assert html =~ "Notifications"
  end

  test "can switch to trading section", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Trading")
    |> render_click()

    html = render(view)
    assert html =~ "Trading Configuration"
    assert html =~ "Default Position Size"
  end

  test "can switch to risk management section", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Risk Management")
    |> render_click()

    html = render(view)
    assert html =~ "Risk Management"
    assert html =~ "Max Risk Per Trade"
  end

  test "can switch to api configuration section", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "API Configuration")
    |> render_click()

    html = render(view)
    assert html =~ "API Configuration"
    assert html =~ "Alpaca API Integration"
  end

  test "preferences section shows notification settings", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    html = render(view)
    assert html =~ "Enable Notifications"
    assert html =~ "Email Alerts"
    assert html =~ "Sound Notifications"
  end

  test "preferences section shows automation settings", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    html = render(view)
    assert html =~ "Automation"
    assert html =~ "Auto-Execute Signals"
  end

  test "can save preferences", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> form("form",
      preferences: %{
        notifications_enabled: "true",
        email_alerts: "false"
      }
    )
    |> render_submit()

    assert render(view) =~ "Preferences saved successfully"
  end

  test "trading section shows position size settings", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Trading")
    |> render_click()

    html = render(view)
    assert html =~ "Default Position Size"
    assert html =~ "Max Open Positions"
  end

  test "trading section shows order type settings", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Trading")
    |> render_click()

    html = render(view)
    assert html =~ "Default Order Type"
    assert html =~ "Time in Force"
  end

  test "can save trading settings", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Trading")
    |> render_click()

    view
    |> form("form",
      trading: %{
        default_position_size: "200",
        max_open_positions: "10"
      }
    )
    |> render_submit()

    assert render(view) =~ "Trading settings saved successfully"
  end

  test "risk section shows risk per trade setting", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Risk Management")
    |> render_click()

    html = render(view)
    assert html =~ "Max Risk Per Trade"
    assert html =~ "percentage of account"
  end

  test "risk section shows daily loss limit", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Risk Management")
    |> render_click()

    html = render(view)
    assert html =~ "Max Daily Loss"
    assert html =~ "Stop trading after this loss"
  end

  test "risk section shows position size method", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Risk Management")
    |> render_click()

    html = render(view)
    assert html =~ "Position Size Method"
  end

  test "risk section shows require stop loss option", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Risk Management")
    |> render_click()

    html = render(view)
    assert html =~ "Require Stop Loss"
    assert html =~ "Prevent trades without stop loss"
  end

  test "can save risk settings", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Risk Management")
    |> render_click()

    view
    |> form("form",
      risk: %{
        max_risk_per_trade: "3.0",
        max_daily_loss: "1000.0"
      }
    )
    |> render_submit()

    assert render(view) =~ "Risk management settings saved successfully"
  end

  test "api section shows api key fields", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "API Configuration")
    |> render_click()

    html = render(view)
    assert html =~ "API Key"
    assert html =~ "Secret Key"
    assert has_element?(view, "input[name='api[alpaca_api_key]']")
    assert has_element?(view, "input[name='api[alpaca_secret_key]']")
  end

  test "api section shows paper trading option", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "API Configuration")
    |> render_click()

    html = render(view)
    assert html =~ "Use Paper Trading"
    assert html =~ "paper trading environment"
  end

  test "api section shows connection status", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "API Configuration")
    |> render_click()

    html = render(view)
    assert html =~ "API Connected"
  end

  test "can test api connection", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "API Configuration")
    |> render_click()

    view
    |> element("button", "Test Connection")
    |> render_click()

    assert render(view) =~ "API connection successful"
  end

  test "can save api configuration", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "API Configuration")
    |> render_click()

    view
    |> form("form",
      api: %{
        alpaca_api_key: "PKNEWKEY123",
        alpaca_secret_key: "secret123"
      }
    )
    |> render_submit()

    assert render(view) =~ "API configuration saved successfully"
  end

  test "shows save button in each section", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    # Preferences
    assert has_element?(view, "button", "Save Preferences")

    # Trading
    view
    |> element("button", "Trading")
    |> render_click()

    assert has_element?(view, "button", "Save Trading Settings")

    # Risk
    view
    |> element("button", "Risk Management")
    |> render_click()

    assert has_element?(view, "button", "Save Risk Settings")

    # API
    view
    |> element("button", "API Configuration")
    |> render_click()

    assert has_element?(view, "button", "Save API Configuration")
  end

  test "preferences has checkbox inputs", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    assert has_element?(view, "input[type='checkbox'][name='preferences[notifications_enabled]']")
    assert has_element?(view, "input[type='checkbox'][name='preferences[email_alerts]']")
    assert has_element?(view, "input[type='checkbox'][name='preferences[sound_enabled]']")
  end

  test "trading has number inputs", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "Trading")
    |> render_click()

    assert has_element?(view, "input[type='number'][name='trading[default_position_size]']")
    assert has_element?(view, "input[type='number'][name='trading[max_open_positions]']")
  end

  test "shows informational text for api section", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/settings")

    view
    |> element("button", "API Configuration")
    |> render_click()

    html = render(view)
    assert html =~ "alpaca.markets"
    assert html =~ "Get your API keys"
  end
end
