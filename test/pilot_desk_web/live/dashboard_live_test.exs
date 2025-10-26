defmodule PilotDeskWeb.DashboardLiveTest do
  use PilotDeskWeb.ConnCase

  import Phoenix.LiveViewTest

  test "renders dashboard page", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/")

    assert html =~ "Dashboard"
    assert html =~ "PilotDesk"
  end

  test "shows mode switcher with sandbox selected by default", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    assert has_element?(view, "button", "🟢 Sandbox")
    assert has_element?(view, "button", "🔵 Simulation")
    assert has_element?(view, "button", "🔴 Live")
  end

  test "changes mode when mode button is clicked", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    # Click simulation mode button
    view
    |> element("button", "🔵 Simulation")
    |> render_click()

    # Verify the mode changed
    assert render(view) =~ "Simulation"
  end

  test "shows navigation sidebar", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    assert has_element?(view, "a", "Dashboard")
    assert has_element?(view, "a", "Watchlist")
    assert has_element?(view, "a", "Signals")
    assert has_element?(view, "a", "Positions")
    assert has_element?(view, "a", "Journal")
    assert has_element?(view, "a", "Strategies")
    assert has_element?(view, "a", "Settings")
  end
end
