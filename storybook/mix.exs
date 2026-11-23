defmodule ArcoLiveStorybook.MixProject do
  use Mix.Project

  def project do
    [
      app: :arco_live_storybook,
      version: "0.1.0",
      elixir: "~> 1.20",
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      listeners: [Phoenix.CodeReloader]
    ]
  end

  def application do
    [
      mod: {ArcoLiveStorybook.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  defp deps do
    [
      {:arco_live, path: ".."},
      {:bandit, "~> 1.0"},
      {:esbuild, "~> 0.8", only: :dev, runtime: false},
      {:jason, "~> 1.4"},
      {:phoenix, "~> 1.8"},
      {:phoenix_html, "~> 4.0"},
      {:phoenix_live_reload, "~> 1.5", only: :dev},
      {:phoenix_live_view, "~> 1.1"},
      {:phoenix_storybook, "~> 1.5"}
    ]
  end

  defp aliases do
    [
      setup: ["deps.get", "cmd --cd .. mix setup", "assets.build"],
      "assets.build": [
        "cmd --cd .. npm run build",
        "esbuild arco_live_storybook_js",
        "esbuild arco_live_storybook_css"
      ],
      "phx.server": ["compile", "cmd mix deps.compile arco_live --force", "phx.server"]
    ]
  end
end
