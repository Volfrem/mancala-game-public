defmodule MancalaWeb.Stories.Board do
  use PhoenixStorybook.Story, :component
  def layout, do: :one_column
  def function, do: &MancalaWeb.GameComponents.board/1

  def variations do
    [%Variation{id: :initial, attributes: %{game: Mancala.Game.new()}}]
  end
end
