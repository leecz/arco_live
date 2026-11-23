defmodule ArcoLiveStorybook.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {Phoenix.PubSub, name: ArcoLiveStorybook.PubSub},
      ArcoLiveStorybookWeb.Endpoint
    ]

    Supervisor.start_link(children,
      strategy: :one_for_one,
      name: ArcoLiveStorybook.Supervisor
    )
  end

  @impl true
  def config_change(changed, _new, removed) do
    ArcoLiveStorybookWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
