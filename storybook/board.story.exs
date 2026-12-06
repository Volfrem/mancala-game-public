defmodule MancalaWeb.Stories.Board do
  use PhoenixStorybook.Story, :component
  def layout, do: :one_column
  def function, do: &MancalaWeb.GameComponents.board/1

  def variations do
    game = Mancala.Game.new()

    [
      %Variation{id: :initial, attributes: %{game: game}},
      %Variation{
        id: :after_move,
        attributes: %{game: Mancala.Game.sow(game, 1, 5), id_prefix: "after-move-"}
      },
      %Variation{
        id: :extra_turn,
        attributes: %{game: Mancala.Game.sow(game, 1, 3), id_prefix: "extra-turn-"}
      }
    ]
  end
end
