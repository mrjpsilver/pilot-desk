defmodule PilotDeskWeb.PageController do
  use PilotDeskWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
