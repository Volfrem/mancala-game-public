defmodule Mancala.Computer do
  @moduledoc "Chooses a legal move for Player 2 using one-move lookahead."
  alias Mancala.Game

  def choose_pit(%Game{current_player: 2, result: nil} = game) do
    game.player_2_pits
    |> Enum.with_index(1)
    |> Enum.filter(fn {seeds, _pit} -> seeds > 0 end)
    |> Enum.map(fn {_seeds, pit} -> pit end)
    |> Enum.max_by(fn pit -> score(Game.sow(game, 2, pit)) end, fn -> nil end)
  end

  def choose_pit(%Game{}), do: nil

  defp score(%Game{} = game) do
    outcome =
      case game.result do
        {:winner, 2} -> 2
        {:winner, 1} -> 0
        _ -> 1
      end

    {outcome, is_nil(game.result) and game.current_player == 2,
     game.player_2_store - game.player_1_store}
  end
end
