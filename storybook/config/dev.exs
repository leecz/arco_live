import Config

config :arco_live_storybook, ArcoLiveStorybookWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4040],
  server: true,
  check_origin: false,
  code_reloader: true,
  debug_errors: true,
  secret_key_base: String.duplicate("arco-live-development", 4),
  reloadable_apps: [:arco_live, :arco_live_storybook],
  watchers: [
    esbuild_js:
      {Esbuild, :install_and_run, [:arco_live_storybook_js, ~w(--sourcemap=inline --watch)]},
    esbuild_css:
      {Esbuild, :install_and_run, [:arco_live_storybook_css, ~w(--sourcemap=inline --watch)]}
  ],
  live_reload: [
    patterns: [
      ~r"priv/static/.*(js|css)$",
      ~r"lib/arco_live_storybook_web/.*(ex|heex)$",
      ~r"storybook/.*exs$",
      ~r"../lib/arco_live/.*ex$",
      ~r"../css/.*css$",
      ~r"../js/.*js$"
    ]
  ]

config :arco_live_storybook, dev_routes: true

config :phoenix_live_reload,
  dirs: ["lib/arco_live_storybook_web", "storybook", "../lib", "../css", "../js"]

config :logger, :console, format: "[$level] $message\n"
config :phoenix, :stacktrace_depth, 20
config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_view,
  debug_heex_annotations: true,
  enable_expensive_runtime_checks: true
