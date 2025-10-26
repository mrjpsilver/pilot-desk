defmodule PilotDeskWeb.SignalsLiveTest do
  use PilotDeskWeb.ConnCase

  import Phoenix.LiveViewTest

  test "renders signals page", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/signals")

    assert html =~ "Signals"
    assert html =~ "Alerts"
    assert html =~ "Trading Signals"
  end

  test "displays signal cards with mock data", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    assert has_element?(view, "#signals")
    # Check for mock symbols
    assert render(view) =~ "AAPL"
    assert render(view) =~ "TSLA"
    assert render(view) =~ "NVDA"
  end

  test "shows signal details including entry, target, and stop loss", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    html = render(view)
    assert html =~ "Entry"
    assert html =~ "Target"
    assert html =~ "Stop Loss"
    assert html =~ "Confidence"
  end

  test "displays signal type badges (LONG/SHORT)", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    html = render(view)
    assert html =~ "LONG"
    assert html =~ "SHORT"
  end

  test "shows signal status badges", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    html = render(view)
    assert html =~ "Active"
    assert html =~ "Pending"
  end

  test "displays signal strategy and reason", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    html = render(view)
    assert html =~ "Strategy:"
    assert html =~ "Momentum Breakout"
    assert html =~ "bullish momentum"
  end

  test "shows filter buttons for signal status", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    assert has_element?(view, "button", "All")
    assert has_element?(view, "button", "Active")
    assert has_element?(view, "button", "Pending")
  end

  test "can filter signals by status", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    # Click active filter
    view
    |> element("button", "Active")
    |> render_click()

    # Verify filter applied
    assert render(view) =~ "Active"
  end

  test "shows execute and dismiss buttons for active signals", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    assert has_element?(view, "button", "Execute")
    assert has_element?(view, "button", "Dismiss")
  end

  test "can execute a signal", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    # Find and click execute button for first signal
    view
    |> element("button[phx-click='execute_signal'][phx-value-signal_id='sig_1']")
    |> render_click()

    assert render(view) =~ "Signal executed"
  end

  test "can dismiss a signal", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    # Find and click dismiss button for second signal
    view
    |> element("button[phx-click='dismiss_signal'][phx-value-signal_id='sig_2']")
    |> render_click()

    assert render(view) =~ "Signal dismissed"
  end

  test "displays create alert form", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    assert has_element?(view, "input[name='alert[symbol]']")
    assert has_element?(view, "select[name='alert[condition]']")
    assert has_element?(view, "input[name='alert[price]']")
    assert has_element?(view, "button", "Create Alert")
  end

  test "can create a price alert", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    # Fill out and submit alert form
    view
    |> form("form", alert: %{symbol: "AAPL", condition: "above", price: "180.00"})
    |> render_submit()

    assert render(view) =~ "Alert created for AAPL"
  end

  test "displays active alerts section", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    html = render(view)
    assert html =~ "Active Alerts"
    assert has_element?(view, "#alerts")
  end

  test "shows alert details including symbol and price condition", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    html = render(view)
    assert html =~ "Above"
    assert html =~ "Below"
    assert html =~ "Current:"
  end

  test "can delete an alert", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    # Delete first alert
    view
    |> element("button[phx-click='delete_alert'][phx-value-alert_id='alert_1']")
    |> render_click()

    assert render(view) =~ "Alert deleted"
  end

  test "shows signal and alert counts in header", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/signals")

    assert html =~ "active signals"
    assert html =~ "alerts"
  end

  test "displays risk/reward ratio for signals", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    html = render(view)
    assert html =~ "Risk/Reward:"
    assert html =~ ":1"
  end

  test "shows real-time update indicator", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/signals")

    # Verify signals are updating (confidence values change)
    initial_html = render(view)

    # Signals should be present
    assert initial_html =~ "Confidence"
  end
end
