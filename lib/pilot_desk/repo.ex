defmodule PilotDesk.Repo do
  use Ecto.Repo,
    otp_app: :pilot_desk,
    adapter: Ecto.Adapters.Postgres
end
