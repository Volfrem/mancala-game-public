defmodule Mancala.Game do
  @moduledoc "Rules and state for a six-pit, four-seed Kalah game."
  defstruct player_1_pits: [],
            player_2_pits: [],
            player_1_store: 0,
            player_2_store: 0,
            current_player: 1,
            extra_turn_streak: 0,
            result: nil

  def new do
    %__MODULE__{player_1_pits: List.duplicate(4, 6), player_2_pits: List.duplicate(4, 6)}
  end

  def sow(game, player, pit), do: elem(sow_with_trace(game, player, pit), 0)

  @doc "Returns the updated game and the transfers in the order they happen."
  def sow_with_trace(%__MODULE__{current_player: player, result: nil} = game, player, pit)
      when player in [1, 2] and is_integer(pit) and pit in 1..6 do
    {own_pits, own_store, other_pits} =
      case player do
        1 -> {game.player_1_pits, game.player_1_store, game.player_2_pits}
        2 -> {game.player_2_pits, game.player_2_store, game.player_1_pits}
      end

    index = pit - 1

    case Enum.at(own_pits, index) do
      0 ->
        {game, []}

      seeds ->
        # Both rows are numbered in sowing order. The opponent's store is not on this ring.
        store_index = length(own_pits)
        ring = List.replace_at(own_pits, index, 0) ++ [own_store | other_pits]
        size = length(ring)
        landing_index = rem(index + seeds, size)

        destinations = Enum.map(1..seeds, &rem(index + &1, size))

        ring =
          Enum.reduce(destinations, ring, fn destination, board ->
            List.update_at(board, destination, &(&1 + 1))
          end)

        {own_pits, [sown_store | other_pits]} = Enum.split(ring, store_index)

        {own_pits, own_store, other_pits} =
          capture(own_pits, sown_store, other_pits, landing_index)

        {current_player, extra_turn_streak} =
          if landing_index == store_index do
            {player, game.extra_turn_streak + 1}
          else
            {3 - player, 0}
          end

        updated_game =
          case player do
            1 ->
              %{
                game
                | player_1_pits: own_pits,
                  player_1_store: own_store,
                  player_2_pits: other_pits,
                  current_player: current_player,
                  extra_turn_streak: extra_turn_streak
              }

            2 ->
              %{
                game
                | player_2_pits: own_pits,
                  player_2_store: own_store,
                  player_1_pits: other_pits,
                  current_player: current_player,
                  extra_turn_streak: extra_turn_streak
              }
          end

        finished_game = finish_if_empty_side(updated_game)

        sow = %{
          kind: :sow,
          from: pit_id(player, pit),
          drops: Enum.map(destinations, &%{to: ring_id(player, &1, store_index), count: 1})
        }

        {finished_game,
         [sow] ++
           capture_trace(player, landing_index, own_store - sown_store) ++
           sweep_trace(updated_game, finished_game)}
    end
  end

  def sow_with_trace(%__MODULE__{} = game, _player, _pit), do: {game, []}

  defp pit_id(player, pit), do: "player-#{player}-pit-#{pit}"
  defp store_id(player), do: "player-#{player}-store"

  defp ring_id(player, index, size) when index < size, do: pit_id(player, index + 1)
  defp ring_id(player, size, size), do: store_id(player)
  defp ring_id(player, index, size), do: pit_id(3 - player, index - size)

  defp capture_trace(_player, _landing, 0), do: []

  defp capture_trace(player, landing, count) do
    store = store_id(player)

    [
      %{
        kind: :capture,
        transfers: [
          %{from: pit_id(player, landing + 1), to: store, count: 1},
          %{from: pit_id(3 - player, 6 - landing), to: store, count: count - 1}
        ]
      }
    ]
  end

  defp sweep_trace(_before, %{result: nil}), do: []

  defp sweep_trace(before, _finished) do
    transfers =
      for {player, pits} <- [{1, before.player_1_pits}, {2, before.player_2_pits}],
          {count, pit} <- Enum.with_index(pits, 1),
          count > 0,
          do: %{from: pit_id(player, pit), to: store_id(player), count: count}

    if transfers == [], do: [], else: [%{kind: :sweep, transfers: transfers}]
  end

  defp capture(own_pits, own_store, other_pits, landing_index)
       when landing_index < length(own_pits) do
    # The rows run in opposite directions, so pit 1 faces pit 6, pit 2 faces pit 5, and so on.
    opposite_index = length(other_pits) - 1 - landing_index

    # A count of one after sowing means the pit was empty just before the last seed landed.
    case {Enum.at(own_pits, landing_index), Enum.at(other_pits, opposite_index)} do
      {1, opposite_seeds} when opposite_seeds > 0 ->
        {List.replace_at(own_pits, landing_index, 0), own_store + 1 + opposite_seeds,
         List.replace_at(other_pits, opposite_index, 0)}

      _ ->
        {own_pits, own_store, other_pits}
    end
  end

  defp capture(own_pits, own_store, other_pits, _landing_index),
    do: {own_pits, own_store, other_pits}

  defp finish_if_empty_side(game) do
    remaining_1 = Enum.sum(game.player_1_pits)
    remaining_2 = Enum.sum(game.player_2_pits)

    if remaining_1 == 0 or remaining_2 == 0 do
      score_1 = game.player_1_store + remaining_1
      score_2 = game.player_2_store + remaining_2

      result =
        cond do
          score_1 > score_2 -> {:winner, 1}
          score_2 > score_1 -> {:winner, 2}
          true -> :draw
        end

      empty_pits = List.duplicate(0, 6)

      %{
        game
        | player_1_pits: empty_pits,
          player_2_pits: empty_pits,
          player_1_store: score_1,
          player_2_store: score_2,
          current_player: nil,
          extra_turn_streak: 0,
          result: result
      }
    else
      game
    end
  end
end
