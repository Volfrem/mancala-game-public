defmodule MancalaWeb.Stories.Board do
  use PhoenixStorybook.Story, :component
  def layout, do: :one_column
  def function, do: &MancalaWeb.GameComponents.board/1

  def variations do
    game = Mancala.Game.new()
    after_move = Mancala.Game.sow(game, 1, 5)

    after_capture =
      after_move
      |> Mancala.Game.sow(2, 1)
      |> Mancala.Game.sow(1, 1)

    near_finish = %{game | player_1_pits: [0, 0, 0, 0, 0, 1], player_1_store: 23}
    crowded = %{game | player_1_pits: [0, 19, 1, 1, 1, 2]}

    [
      %Variation{id: :initial, attributes: %{game: game}},
      %Variation{
        id: :after_move,
        attributes: %{game: after_move, id_prefix: "after-move-"}
      },
      %Variation{
        id: :extra_turn,
        attributes: %{game: Mancala.Game.sow(game, 1, 3), id_prefix: "extra-turn-"}
      },
      %Variation{
        id: :after_capture,
        attributes: %{game: after_capture, id_prefix: "after-capture-"}
      },
      %Variation{id: :crowded, attributes: %{game: crowded, id_prefix: "crowded-"}},
      %Variation{
        id: :finished,
        attributes: %{game: Mancala.Game.sow(near_finish, 1, 6), id_prefix: "finished-"}
      }
    ]
  end
end
