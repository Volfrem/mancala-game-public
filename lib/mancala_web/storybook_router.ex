defmodule MancalaWeb.StorybookRouter do
  use Phoenix.Router

  if Application.compile_env(:mancala, :storybook, false) do
    import PhoenixStorybook.Router
    storybook_assets()
    live_storybook "/", backend_module: MancalaWeb.Storybook
  end
end
