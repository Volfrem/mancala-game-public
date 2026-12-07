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

  test "a move can lap the board twice, refilling the source and skipping the other store" do
    for {player, own_pits, own_store, other_pits, other_store} <- [
          {1, :player_1_pits, :player_1_store, :player_2_pits, :player_2_store},
          {2, :player_2_pits, :player_2_store, :player_1_pits, :player_1_store}
        ] do
      game =
        Game.new()
        |> Map.replace!(:current_player, player)
        |> Map.replace!(own_pits, [1, 1, 1, 1, 1, 27])
        |> Map.replace!(other_pits, [2, 2, 2, 2, 2, 2])
        |> Map.replace!(own_store, 1)
        |> Map.replace!(other_store, 3)

      result = Game.sow(game, player, 6)

      assert Map.fetch!(result, own_pits) == [3, 3, 3, 3, 3, 2]
      assert Map.fetch!(result, other_pits) == [4, 4, 4, 4, 4, 4]
      assert Map.fetch!(result, own_store) == 4
      assert Map.fetch!(result, other_store) == 3
      assert total_seeds(game) == 48
      assert total_seeds(result) == 48
    end
  end

  test "only the final seed earns an extra turn, even after a lap" do
    for {seeds, expected_player} <- [{14, 1}, {15, 2}] do
      initial = Game.new()
      game = %{initial | player_1_pits: [1, 1, 1, 1, 1, seeds], player_1_store: 19 - seeds}

      result = Game.sow(game, 1, 6)

      assert result.player_1_store == game.player_1_store + 2
      assert result.player_2_store == game.player_2_store
      assert result.current_player == expected_player
      assert total_seeds(result) == 48
    end
  end

  test "either player can capture when a full lap ends in the emptied source pit" do
    for {player, own_pits, own_store, other_pits} <- [
          {1, :player_1_pits, :player_1_store, :player_2_pits},
          {2, :player_2_pits, :player_2_store, :player_1_pits}
        ] do
      game =
        Game.new()
        |> Map.replace!(:current_player, player)
        |> Map.replace!(own_pits, [1, 1, 1, 1, 1, 13])
        |> Map.replace!(own_store, 6)

      result = Game.sow(game, player, 6)

      assert Map.fetch!(result, own_pits) == [2, 2, 2, 2, 2, 0]
      assert Map.fetch!(result, other_pits) == [0, 5, 5, 5, 5, 5]
      assert Map.fetch!(result, own_store) == 13
      assert result.current_player != player
      assert total_seeds(result) == 48
    end
  end

  test "an empty opposite pit leaves the landing seed in the mover's pit" do
    game = %{
      Game.new()
      | player_1_pits: [4, 4, 4, 1, 0, 4],
        player_1_store: 7,
        player_2_pits: [4, 0, 4, 4, 4, 4],
        player_2_store: 4
    }

    result = Game.sow(game, 1, 4)

    assert result.player_1_pits == [4, 4, 4, 0, 1, 4]
    assert result.player_1_store == game.player_1_store
    assert result.player_2_pits == game.player_2_pits
  end

  test "a pit filled earlier in the same move is not empty for the final seed" do
    game = %{Game.new() | player_1_pits: [17, 1, 1, 1, 0, 1], player_1_store: 3}

    result = Game.sow(game, 1, 1)

    assert result.player_1_pits == [1, 3, 3, 3, 2, 2]
    assert result.player_2_pits == [5, 5, 5, 5, 5, 5]
    assert result.player_1_store == 4
  end

  test "a final seed on the opponent's side cannot capture even in an empty pit" do
    game = %{Game.new() | player_2_pits: [4, 0, 4, 4, 4, 4], player_2_store: 4}

    result = Game.sow(game, 1, 5)

    assert result.player_2_pits == [5, 1, 4, 4, 4, 4]
    assert result.player_1_store == 1
    assert result.player_2_store == 4
  end

  test "an empty side finishes the game even when the last seed lands in the mover's store" do
    game = %{
      Game.new()
      | player_1_pits: [0, 0, 0, 0, 0, 1],
        player_1_store: 3,
        player_2_store: 20,
        extra_turn_streak: 2
    }

    result = Game.sow(game, 1, 6)

    assert result.result == {:winner, 2}
    assert result.current_player == nil
    assert result.extra_turn_streak == 0
    assert result.player_1_pits == [0, 0, 0, 0, 0, 0]
    assert result.player_2_pits == [0, 0, 0, 0, 0, 0]
    assert {result.player_1_store, result.player_2_store} == {4, 44}
    assert Game.sow(result, 1, 6) == result
    assert Game.sow(result, 2, 1) == result
  end

  test "exceeding 24 seeds does not finish a game while both sides still have seeds" do
    game = %{
      Game.new()
      | player_1_pits: [3, 4, 4, 4, 4, 1],
        player_1_store: 24,
        player_2_pits: [1, 1, 1, 1, 0, 0]
    }

    result = Game.sow(game, 1, 6)

    assert result.player_1_store == 25
    assert result.current_player == 1
    assert result.extra_turn_streak == 1
    assert result.result == nil
    assert total_seeds(result) == 48
  end

  defp total_seeds(game) do
    Enum.sum(game.player_1_pits ++ game.player_2_pits) + game.player_1_store + game.player_2_store
  end
end
