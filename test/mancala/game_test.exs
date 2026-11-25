defmodule Mancala.GameTest do
  use ExUnit.Case, async: true
  alias Mancala.Game

  test "new game gives each player six pits of four seeds" do
    game = Game.new()
    assert game.player_1_pits == [4, 4, 4, 4, 4, 4]
    assert game.player_2_pits == [4, 4, 4, 4, 4, 4]
    assert Enum.sum(game.player_1_pits ++ game.player_2_pits) == 48
  end

  test "stores are empty and player one starts" do
    assert %Game{player_1_store: 0, player_2_store: 0, current_player: 1} = Game.new()
  end
end
