defmodule PilotDeskWeb.StrategiesLiveTest do
  use PilotDeskWeb.ConnCase

  import Phoenix.LiveViewTest

  test "renders strategies page", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/strategies")

    assert html =~ "Trading Strategies"
    assert html =~ "New Strategy"
  end

  test "displays strategy counts", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/strategies")

    assert html =~ "active"
    assert html =~ "total"
  end

  test "shows new strategy button", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    assert has_element?(view, "button", "New Strategy")
  end

  test "can toggle strategy form", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Form should not be visible initially
    refute render(view) =~ "Create New Strategy"

    # Click new strategy button
    view
    |> element("button", "New Strategy")
    |> render_click()

    # Form should now be visible
    assert render(view) =~ "Create New Strategy"
  end

  test "shows strategy form fields", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Open form
    view
    |> element("button", "New Strategy")
    |> render_click()

    html = render(view)
    assert html =~ "Strategy Name"
    assert html =~ "Description"
    assert html =~ "Strategy Type"
    assert has_element?(view, "input[name='strategy[name]']")
    assert has_element?(view, "textarea[name='strategy[description]']")
    assert has_element?(view, "select[name='strategy[type]']")
  end

  test "can create a strategy", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Open form
    view
    |> element("button", "New Strategy")
    |> render_click()

    # Submit new strategy
    view
    |> form("form",
      strategy: %{
        name: "Test Strategy",
        description: "This is a test strategy",
        type: "momentum"
      }
    )
    |> render_submit()

    assert render(view) =~ "Strategy created"
    assert render(view) =~ "Test Strategy"
  end

  test "displays mock strategy cards", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    html = render(view)
    # Check for mock strategy names
    assert html =~ "Momentum Breakout"
    assert html =~ "Mean Reversion"
    assert html =~ "Trend Following"
  end

  test "shows strategy details", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    html = render(view)
    assert html =~ "Momentum Breakout"
    assert html =~ "Identifies stocks breaking out"
  end

  test "displays strategy status badges", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    html = render(view)
    assert html =~ "Active"
    assert html =~ "Inactive"
  end

  test "shows performance metrics for strategies", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    html = render(view)
    assert html =~ "Performance Metrics"
    assert html =~ "Win Rate"
    assert html =~ "Total Signals"
    assert html =~ "Profit Factor"
  end

  test "displays strategy parameters", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    html = render(view)
    assert html =~ "Parameters"
    assert html =~ "Volume threshold"
  end

  test "shows strategy type", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    html = render(view)
    assert html =~ "Type:"
    assert html =~ "Momentum"
  end

  test "displays last signal timestamp", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    html = render(view)
    assert html =~ "Last signal"
  end

  test "shows filter buttons", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    assert has_element?(view, "button", "All")
    assert has_element?(view, "button", "Active")
    assert has_element?(view, "button", "Inactive")
  end

  test "can filter strategies by status", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Click active filter
    view
    |> element("button", "Active")
    |> render_click()

    html = render(view)
    # Should still show active strategies
    assert html =~ "Momentum Breakout"
  end

  test "shows activate/deactivate buttons", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    html = render(view)
    assert html =~ "Deactivate"
    assert html =~ "Activate"
  end

  test "can toggle strategy status", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Toggle first strategy (should be active)
    view
    |> element("button[phx-click='toggle_status'][phx-value-strategy_id='strat_1']")
    |> render_click()

    assert render(view) =~ "Strategy deactivated"
  end

  test "shows delete button for strategies", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Should have delete buttons
    assert has_element?(view, "button[phx-click='delete_strategy']")
  end

  test "can delete a strategy", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Delete first strategy
    view
    |> element("button[phx-click='delete_strategy'][phx-value-strategy_id='strat_1']")
    |> render_click()

    assert render(view) =~ "Strategy deleted"
  end

  test "form has cancel button", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Open form
    view
    |> element("button", "New Strategy")
    |> render_click()

    assert has_element?(view, "button", "Cancel")
  end

  test "can cancel form", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Open form
    view
    |> element("button", "New Strategy")
    |> render_click()

    assert render(view) =~ "Create New Strategy"

    # Click cancel
    view
    |> element("button", "Cancel")
    |> render_click()

    # Form should be hidden
    refute render(view) =~ "Create New Strategy"
  end

  test "shows strategy type options in form", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Open form
    view
    |> element("button", "New Strategy")
    |> render_click()

    html = render(view)
    assert html =~ "Momentum"
    assert html =~ "Mean Reversion"
    assert html =~ "Trend Following"
  end

  test "displays avg gain and loss", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    html = render(view)
    assert html =~ "Avg Gain/Loss"
  end

  test "shows grid layout for strategy cards", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/strategies")

    # Should have grid container
    assert has_element?(view, "#strategies")
  end
end
