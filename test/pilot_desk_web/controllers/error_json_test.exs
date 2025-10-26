defmodule PilotDeskWeb.ErrorJSONTest do
  use PilotDeskWeb.ConnCase, async: true

  test "renders 404" do
    assert PilotDeskWeb.ErrorJSON.render("404.json", %{}) == %{errors: %{detail: "Not Found"}}
  end

  test "renders 500" do
    assert PilotDeskWeb.ErrorJSON.render("500.json", %{}) ==
             %{errors: %{detail: "Internal Server Error"}}
  end
end
