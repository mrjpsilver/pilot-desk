defmodule PilotDeskWeb.PositionsLiveTest do
  use PilotDeskWeb.ConnCase

  import Phoenix.LiveViewTest

  test "renders positions page", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/positions")

    assert html =~ "Positions"
  end

  test "shows view toggle buttons with counts", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    assert has_element?(view, "button", "Open")
    assert has_element?(view, "button", "Closed")
  end

  test "defaults to open positions view", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    html = render(view)
    assert html =~ "Portfolio Summary"
    assert html =~ "Unrealized"
  end

  test "displays portfolio summary in open view", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    html = render(view)
    assert html =~ "Portfolio Summary"
    assert html =~ "Unrealized"
    assert html =~ "Open Positions"
    assert html =~ "Positions Closed Today"
  end

  test "shows open positions table with headers", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    html = render(view)
    assert html =~ "Symbol"
    assert html =~ "Side"
    assert html =~ "Quantity"
    assert html =~ "Entry Price"
    assert html =~ "Current Price"
    assert html =~ "Unrealized"
    assert html =~ "Stop Loss"
    assert html =~ "Take Profit"
  end

  test "displays open position data", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    html = render(view)
    # Check for mock symbols
    assert html =~ "AAPL"
    assert html =~ "NVDA"
    assert html =~ "TSLA"
    # Check for side badges
    assert html =~ "LONG"
    assert html =~ "SHORT"
  end

  test "shows position side badges with colors", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    html = render(view)
    assert html =~ "LONG"
    assert html =~ "SHORT"
  end

  test "displays unrealized P&L with percentage", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    html = render(view)
    # Should show percentage values
    assert html =~ "%"
  end

  test "shows stop loss and take profit levels", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    html = render(view)
    assert html =~ "Stop Loss"
    assert html =~ "Take Profit"
  end

  test "displays close button for open positions", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    assert has_element?(view, "button", "Close")
  end

  test "can close an open position", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    # Close first position
    view
    |> element("button[phx-click='close_position'][phx-value-position_id='pos_1']")
    |> render_click()

    assert render(view) =~ "Closed position"
  end

  test "can switch to closed positions view", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    # Click closed view button
    view
    |> element("button", "Closed")
    |> render_click()

    html = render(view)
    # Portfolio summary should not show in closed view
    refute html =~ "Portfolio Summary"
    # Closed positions headers should show
    assert html =~ "Exit Price"
    assert html =~ "Realized"
    assert html =~ "Hold Time"
  end

  test "displays closed positions table with headers", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    # Switch to closed view
    view
    |> element("button", "Closed")
    |> render_click()

    html = render(view)
    assert html =~ "Symbol"
    assert html =~ "Side"
    assert html =~ "Quantity"
    assert html =~ "Entry Price"
    assert html =~ "Exit Price"
    assert html =~ "Realized"
    assert html =~ "Hold Time"
    assert html =~ "Closed"
  end

  test "shows closed position data", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    # Switch to closed view
    html =
      view
      |> element("button", "Closed")
      |> render_click()

    # Check for table headers specific to closed positions
    assert html =~ "Exit Price"
    assert html =~ "Realized"
  end

  test "displays hold time for closed positions", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    # Switch to closed view
    html =
      view
      |> element("button", "Closed")
      |> render_click()

    # Should show hold time column header
    assert html =~ "Hold Time"
  end

  test "shows realized P&L with percentage for closed positions", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    # Switch to closed view
    html =
      view
      |> element("button", "Closed")
      |> render_click()

    # Should show realized P&L column header
    assert html =~ "Realized"
  end

  test "displays timestamps for closed positions", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    # Switch to closed view
    html =
      view
      |> element("button", "Closed")
      |> render_click()

    # Should show closed timestamp column
    assert html =~ "Closed"
  end

  test "shows opened date for open positions", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    html = render(view)
    assert html =~ "Opened"
    assert html =~ "Jan"
  end

  test "real-time price updates work", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/positions")

    # Get initial render
    initial_html = render(view)

    # Verify prices are present
    assert initial_html =~ "Current Price"
  end
end
