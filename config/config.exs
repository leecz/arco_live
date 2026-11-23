import Config

if config_env() == :dev do
  config :esbuild,
    version: "0.28.2",
    arco_live_js: [
      args:
        ~w(js/index.js --bundle --sourcemap --format=esm --target=es2022 --outfile=priv/static/arco_live.js),
      cd: Path.expand("..", __DIR__)
    ],
    arco_live_css: [
      args: ~w(css/arco_live.css --bundle --sourcemap --outfile=priv/static/arco_live.css),
      cd: Path.expand("..", __DIR__)
    ],
    arco_live_tokens: [
      args: ~w(css/tokens.css --bundle --sourcemap --outfile=priv/static/tokens.css),
      cd: Path.expand("..", __DIR__)
    ]
end
