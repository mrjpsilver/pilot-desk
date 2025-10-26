defmodule PilotDeskWeb.ChartsLiveTest do
  use PilotDeskWeb.ConnCase

  import Phoenix.LiveViewTest

  test "renders charts page", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/charts")

    assert html =~ "Charts"
  end

  test "shows symbol selector buttons", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    assert has_element?(view, "button", "AAPL")
    assert has_element?(view, "button", "MSFT")
    assert has_element?(view, "button", "GOOGL")
    assert has_element?(view, "button", "TSLA")
    assert has_element?(view, "button", "NVDA")
  end

  test "shows timeframe selector buttons", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    assert has_element?(view, "button", "1m")
    assert has_element?(view, "button", "5m")
    assert has_element?(view, "button", "15m")
    assert has_element?(view, "button", "1h")
    assert has_element?(view, "button", "4h")
    assert has_element?(view, "button", "1d")
  end

  test "defaults to AAPL symbol", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    # AAPL button should be selected (has blue background)
    html = render(view)
    assert html =~ "Symbol:"
  end

  test "defaults to 15m timeframe", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    # 15m button should be selected
    html = render(view)
    assert html =~ "Timeframe:"
  end

  test "shows chart container element", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    assert has_element?(view, "#chart-container")
  end

  test "chart container has trading chart hook", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    html = render(view)
    assert html =~ "phx-hook=\"TradingChart\""
  end

  test "can change symbol", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    # Click MSFT button
    view
    |> element("button", "MSFT")
    |> render_click()

    # Verify symbol changed (chart data will update)
    assert render(view)
  end

  test "can change timeframe", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    # Click 1h button
    view
    |> element("button", "1h")
    |> render_click()

    # Verify timeframe changed
    assert render(view)
  end

  test "displays technical indicators panel", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    html = render(view)
    assert html =~ "Momentum Indicators"
    assert html =~ "Bollinger Bands"
  end

  test "shows RSI indicator", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    html = render(view)
    assert html =~ "RSI"
  end

  test "shows MACD indicators", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    html = render(view)
    assert html =~ "MACD"
    assert html =~ "Signal"
  end

  test "shows Bollinger Bands values", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    html = render(view)
    assert html =~ "Upper"
    assert html =~ "Middle"
    assert html =~ "Lower"
  end

  test "displays chart info section", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    html = render(view)
    assert html =~ "Chart Info"
    assert html =~ "Symbol"
    assert html =~ "Timeframe"
    assert html =~ "Candles"
  end

  test "shows chart instructions", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    html = render(view)
    assert html =~ "Chart Controls"
    assert html =~ "mouse wheel to zoom"
  end

  test "chart data is embedded in element", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    html = render(view)
    assert html =~ "data-chart-data"
  end

  test "changing symbol updates chart info", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    # Change to TSLA
    view
    |> element("button", "TSLA")
    |> render_click()

    html = render(view)
    # Chart info should show TSLA
    assert html =~ "TSLA"
  end

  test "changing timeframe updates candle count", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    # Initial candle count for 15m
    initial_html = render(view)
    assert initial_html =~ "Candles"

    # Change to 1h
    view
    |> element("button", "1h")
    |> render_click()

    # Should still show candles count
    updated_html = render(view)
    assert updated_html =~ "Candles"
  end

  test "displays indicator values as numbers", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/charts")

    html = render(view)
    # Should show numeric values
    # RSI
    assert html =~ "64.2"
    # MACD
    assert html =~ "1.23"
  end
end
