defmodule MancalaWeb.Stories.Welcome do
  use PhoenixStorybook.Story, :component
  def function, do: &MancalaWeb.GameComponents.welcome/1
  def variations, do: [%Variation{id: :default}]
end
