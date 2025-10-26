defmodule PilotDeskWeb.JournalLiveTest do
  use PilotDeskWeb.ConnCase

  import Phoenix.LiveViewTest

  test "renders journal page", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/journal")

    assert html =~ "Trading Journal"
    assert html =~ "New Entry"
  end

  test "displays entry count", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/journal")

    assert html =~ "total entries"
  end

  test "shows new entry button", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    assert has_element?(view, "button", "New Entry")
  end

  test "can toggle entry form", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    # Form should not be visible initially
    refute render(view) =~ "Create Journal Entry"

    # Click new entry button
    view
    |> element("button", "New Entry")
    |> render_click()

    # Form should now be visible
    assert render(view) =~ "Create Journal Entry"
  end

  test "shows entry form fields", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    # Open form
    view
    |> element("button", "New Entry")
    |> render_click()

    html = render(view)
    assert html =~ "Title"
    assert html =~ "Content"
    assert html =~ "Tags"
    assert html =~ "Mood"
    assert has_element?(view, "input[name='entry[title]']")
    assert has_element?(view, "textarea[name='entry[content]']")
    assert has_element?(view, "input[name='entry[tags]']")
    assert has_element?(view, "select[name='entry[mood]']")
  end

  test "can create a journal entry", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    # Open form
    view
    |> element("button", "New Entry")
    |> render_click()

    # Submit new entry
    view
    |> form("form",
      entry: %{
        title: "Test Entry",
        content: "This is a test entry content",
        tags: "test, example",
        mood: "positive"
      }
    )
    |> render_submit()

    assert render(view) =~ "Journal entry created"
    assert render(view) =~ "Test Entry"
  end

  test "displays mock journal entries", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    html = render(view)
    # Check for mock entry titles
    assert html =~ "Strong AAPL Momentum Trade"
    assert html =~ "Lesson: Patience in Entry Timing"
    assert html =~ "TSLA Short - Perfect Setup"
  end

  test "shows entry details including title and content", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    html = render(view)
    assert html =~ "Strong AAPL Momentum Trade"
    assert html =~ "Entered AAPL long"
  end

  test "displays mood badges for entries", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    html = render(view)
    assert html =~ "Win"
    assert html =~ "Lesson"
    assert html =~ "Analysis"
  end

  test "shows tags for entries", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    html = render(view)
    # Should show hashtags for tags
    assert html =~ "#momentum"
    assert html =~ "#lesson"
    assert html =~ "#short"
  end

  test "displays trade references when present", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    html = render(view)
    assert html =~ "AAPL LONG"
    assert html =~ "TSLA SHORT"
  end

  test "shows performance notes when present", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    html = render(view)
    assert html =~ "Performance Notes"
    assert html =~ "Following plan perfectly"
  end

  test "displays entry timestamps", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    html = render(view)
    # Should show formatted dates
    assert html =~ "January"
  end

  test "shows filter buttons", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    assert has_element?(view, "button", "All")
    assert has_element?(view, "button", "Wins")
    assert has_element?(view, "button", "Lessons")
    assert has_element?(view, "button", "Analysis")
  end

  test "can filter entries by mood", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    # Click wins filter
    view
    |> element("button", "Wins")
    |> render_click()

    html = render(view)
    # Should still show positive entries
    assert html =~ "Strong AAPL Momentum Trade"
  end

  test "can delete an entry", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    # Delete first entry
    view
    |> element("button[phx-click='delete_entry'][phx-value-entry_id='entry_1']")
    |> render_click()

    assert render(view) =~ "Journal entry deleted"
  end

  test "shows delete button for each entry", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    # Should have delete buttons
    assert has_element?(view, "button[phx-click='delete_entry']")
  end

  test "form has cancel button", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    # Open form
    view
    |> element("button", "New Entry")
    |> render_click()

    assert has_element?(view, "button", "Cancel")
  end

  test "can cancel form", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    # Open form
    view
    |> element("button", "New Entry")
    |> render_click()

    assert render(view) =~ "Create Journal Entry"

    # Click cancel
    view
    |> element("button", "Cancel")
    |> render_click()

    # Form should be hidden
    refute render(view) =~ "Create Journal Entry"
  end

  test "shows mood options in form", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/journal")

    # Open form
    view
    |> element("button", "New Entry")
    |> render_click()

    html = render(view)
    assert html =~ "Positive"
    assert html =~ "Neutral"
    assert html =~ "Negative"
  end
end
