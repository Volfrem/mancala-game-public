defmodule Mancala.MoveTraceTest do
  use ExUnit.Case, async: true
  alias Mancala.Game

  test "sowing visits wells in order, wrapping past the opposing store for either player" do
    for player <- [1, 2] do
      game = %{Game.new() | current_player: player}
      other = 3 - player
      {result, [sow]} = Game.sow_with_trace(game, player, 5)
      assert result == Game.sow(game, player, 5)
      assert sow.kind == :sow
      assert sow.from == "player-#{player}-pit-5"

      assert Enum.map(sow.drops, & &1.to) == [
               "player-#{player}-pit-6",
               "player-#{player}-store",
               "player-#{other}-pit-1",
               "player-#{other}-pit-2"
             ]

      assert Enum.all?(sow.drops, &(&1.count == 1))
    end

    game = %{Game.new() | player_1_pits: [0, 0, 0, 0, 0, 9]}
    {_, [sow | _]} = Game.sow_with_trace(game, 1, 6)

    assert Enum.map(Enum.take(sow.drops, -3), & &1.to) == [
             "player-2-pit-6",
             "player-1-pit-1",
             "player-1-pit-2"
           ]

    assert Game.sow_with_trace(game, 1, 1) == {game, []}
  end

  test "capture precedes the final sweep and both credit the correct store" do
    game = %{
      Game.new()
      | player_1_pits: [1, 0, 0, 0, 0, 0],
        player_2_pits: [2, 0, 0, 0, 3, 0],
        player_1_store: 19,
        player_2_store: 23
    }

    {result, [sow, capture, sweep]} = Game.sow_with_trace(game, 1, 1)
    assert sow.drops == [%{to: "player-1-pit-2", count: 1}]
    assert capture.kind == :capture

    assert capture.transfers == [
             %{from: "player-1-pit-2", to: "player-1-store", count: 1},
             %{from: "player-2-pit-5", to: "player-1-store", count: 3}
           ]

    assert sweep == %{
             kind: :sweep,
             transfers: [%{from: "player-2-pit-1", to: "player-2-store", count: 2}]
           }

    assert {result.player_1_store, result.player_2_store, result.result} == {23, 25, {:winner, 2}}
  end
end
