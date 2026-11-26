defmodule Mancala.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      MancalaWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:mancala, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Mancala.PubSub},
      # Start a worker by calling: Mancala.Worker.start_link(arg)
      # {Mancala.Worker, arg},
      # Start to serve requests, typically the last entry
      MancalaWeb.Endpoint
    ]

    children =
      if Application.get_env(:mancala, :storybook, false),
        do: children ++ [MancalaWeb.StorybookEndpoint],
        else: children

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Mancala.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    MancalaWeb.Endpoint.config_change(changed, removed)

    if Application.get_env(:mancala, :storybook, false),
      do: MancalaWeb.StorybookEndpoint.config_change(changed, removed)

    :ok
  end
end
