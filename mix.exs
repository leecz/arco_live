defmodule ArcoLive.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/leecz/arco_live"

  def project do
    [
      app: :arco_live,
      version: @version,
      elixir: "~> 1.20",
      source_url: @source_url,
      start_permanent: Mix.env() == :prod,
      description: "An Arco Design inspired UI component library for Phoenix LiveView.",
      package: package(),
      docs: docs(),
      aliases: aliases(),
      deps: deps()
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:phoenix_live_view, "~> 1.0"},
      {:jason, "~> 1.4", only: [:dev, :test]},
      {:esbuild, "~> 0.8", only: :dev, runtime: false},
      {:ex_doc, "~> 0.34", only: :dev, runtime: false},
      {:phoenix_playground, "~> 0.1.6", only: :dev}
    ]
  end

  defp aliases do
    [
      setup: ["deps.get", "assets.setup", "assets.build"],
      "assets.setup": ["esbuild.install --if-missing", "cmd npm install"],
      "assets.build": [
        "esbuild arco_live_js --minify",
        "esbuild arco_live_css --minify",
        "esbuild arco_live_tokens --minify"
      ]
    ]
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      files: ~w(lib js css priv mix.exs README.md LICENSE NOTICE package.json)
    ]
  end

  defp docs do
    [
      main: "ArcoLive",
      source_url: @source_url,
      extras: ["README.md"]
    ]
  end
end
