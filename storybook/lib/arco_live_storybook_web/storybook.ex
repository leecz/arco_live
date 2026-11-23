defmodule ArcoLiveStorybookWeb.Storybook do
  use PhoenixStorybook,
    otp_app: :arco_live_storybook,
    title: "ArcoLive",
    content_path: Path.expand("../../storybook", __DIR__),
    css_path: "/assets/css/storybook.css",
    js_path: "/assets/js/storybook.js",
    sandbox_class: "ar-storybook",
    color_mode: true,
    color_mode_sandbox_dark_class: "ar-dark"
end
