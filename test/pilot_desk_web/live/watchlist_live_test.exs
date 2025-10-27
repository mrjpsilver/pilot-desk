defmodule PilotDeskWeb.WatchlistLiveTest do
  use PilotDeskWeb.ConnCase

  import Phoenix.LiveViewTest
  alias PilotDesk.{Accounts, Watchlist}

  setup do
    # Create a dummy user first (ID 1) so test user becomes ID 2 (matching hardcoded ID in WatchlistLive)
    {:ok, _dummy} = Accounts.create_user(%{
      email: "dummy@example.com",
      name: "Dummy User"
    })

    # Create test user (will be ID 2)
    {:ok, user} = Accounts.create_user(%{
      email: "test@example.com",
      name: "Test User"
    })

    {:ok, [account | _]} = Accounts.create_default_accounts(user.id)

    # Add some watchlist items for user ID 2
    {:ok, _} = Watchlist.add_symbol(user.id, "AAPL", "Test Apple")
    {:ok, _} = Watchlist.add_symbol(user.id, "MSFT", "Test Microsoft")
    {:ok, _} = Watchlist.add_symbol(user.id, "GOOGL", "Test Google")

    %{user: user, account: account}
  end

  test "renders watchlist page", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/watchlist")

    assert html =~ "Watchlist"
    assert html =~ "Add to Watchlist"
  end

  test "displays watchlist items", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/watchlist")

    assert has_element?(view, "#watchlist")
    # Check for mock symbols
    assert has_element?(view, "[id*='AAPL']")
    assert has_element?(view, "[id*='MSFT']")
    assert has_element?(view, "[id*='GOOGL']")
  end

  test "shows search form with input field", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/watchlist")

    assert has_element?(view, "#search-form")
    assert has_element?(view, "input[name='search[symbol]']")
    assert has_element?(view, "button", "Add to Watchlist")
  end

  test "displays price information for each symbol", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/watchlist")

    # Check that price columns exist
    html = render(view)
    assert html =~ "Price"
    assert html =~ "Change"
    assert html =~ "Volume"
  end

  test "shows quick trade buttons for each symbol", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/watchlist")

    assert has_element?(view, "button", "Buy")
    assert has_element?(view, "button", "Sell")
  end

  test "displays stats summary", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/watchlist")

    html = render(view)
    assert html =~ "Symbols Tracked"
    assert html =~ "Gainers"
    assert html =~ "Losers"
  end

  test "can remove symbol from watchlist", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/watchlist")

    # Remove AAPL
    view
    |> element("button[phx-click='remove_symbol'][phx-value-symbol='AAPL']")
    |> render_click()

    # Verify flash message
    assert render(view) =~ "Removed AAPL from watchlist"
  end

  test "quick trade buttons trigger appropriate actions", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/watchlist")

    # Click buy button for AAPL
    html =
      view
      |> element(
        "button[phx-click='quick_trade'][phx-value-symbol='AAPL'][phx-value-action='buy']"
      )
      |> render_click()

    assert html =~ "Quick buy for AAPL"
  end

  test "shows real-time update indicator", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/watchlist")

    assert html =~ "Real-time updates"
  end
end
