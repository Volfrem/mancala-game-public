defmodule MancalaWeb.Stories.BoardMotion do
  use PhoenixStorybook.Story, :component
  alias Mancala.Game

  def layout, do: :one_column
  def function, do: &MancalaWeb.GameComponents.board/1

  def variations do
    game = Game.new()
    wrap = %{game | player_1_pits: [4, 4, 4, 1, 0, 9]}
    capture = game |> Game.sow(1, 5) |> Game.sow(2, 1)
    finish = %{game | player_1_pits: [0, 0, 0, 0, 0, 1], player_1_store: 23}

    for {name, before, pit} <- [{:sowing, wrap, 6}, {:capture, capture, 1}, {:sweep, finish, 6}],
        motion <- ["system", "reduced"] do
      id = "#{name}_#{motion}"
      {after_move, trace} = Game.sow_with_trace(before, 1, pit)

      %Variation{
        id: String.to_atom(id),
        attributes: %{game: after_move, move_trace: trace, id_prefix: id <> "-", motion: motion}
      }
    end
  end
end
