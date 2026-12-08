defmodule MancalaWeb.Stories.Rules do
  use PhoenixStorybook.Story, :component
  def layout, do: :one_column
  def function, do: &MancalaWeb.GameComponents.rules/1

  def variations do
    [
      %Variation{id: :collapsed, attributes: %{details_id: "rules-collapsed"}},
      %Variation{id: :expanded, attributes: %{details_id: "rules-expanded", open: true}}
    ]
  end
end
