import Config

config :arco_live_storybook, ArcoLiveStorybookWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: ArcoLiveStorybookWeb.ErrorHTML, json: ArcoLiveStorybookWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: ArcoLiveStorybook.PubSub,
  live_view: [signing_salt: "nUfCRyaV"]

config :esbuild,
  version: "0.28.2",
  arco_live_storybook_js: [
    args:
      ~w(js/app.js js/storybook.js --bundle --sourcemap --target=es2022 --outdir=../priv/static/assets/js),
    cd: Path.expand("../assets", __DIR__),
    env: %{
      "NODE_PATH" =>
        Path.expand("../../node_modules", __DIR__) <> ":" <> Path.expand("../deps", __DIR__)
    }
  ],
  arco_live_storybook_css: [
    args:
      ~w(css/storybook.css --bundle --sourcemap --outfile=../priv/static/assets/css/storybook.css),
    cd: Path.expand("../assets", __DIR__)
  ]

config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, Jason

if config_env() in [:dev, :test] do
  import_config "#{config_env()}.exs"
end
