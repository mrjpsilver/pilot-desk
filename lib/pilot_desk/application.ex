defmodule PilotDesk.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      PilotDeskWeb.Telemetry,
      PilotDesk.Repo,
      {DNSCluster, query: Application.get_env(:pilot_desk, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: PilotDesk.PubSub},
      # Start the market data server for real-time price updates
      PilotDesk.MarketData.Server,
      # Start a worker by calling: PilotDesk.Worker.start_link(arg)
      # {PilotDesk.Worker, arg},
      # Start to serve requests, typically the last entry
      PilotDeskWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: PilotDesk.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    PilotDeskWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
