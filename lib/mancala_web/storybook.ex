defmodule MancalaWeb.Storybook do
  use PhoenixStorybook,
    otp_app: :mancala,
    content_path: Path.expand("../../storybook", __DIR__),
    css_path: "/assets/css/app.css",
    js_path: "/assets/js/storybook.js",
    sandbox_class: "mancala-ui"
end
