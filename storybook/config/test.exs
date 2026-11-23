import Config

config :arco_live_storybook, ArcoLiveStorybookWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  server: false,
  secret_key_base: String.duplicate("arco-live-test", 8)

config :logger, level: :warning
config :phoenix, :plug_init_mode, :runtime
