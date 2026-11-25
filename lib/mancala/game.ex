defmodule Mancala.Game do
  @moduledoc "Initial state of a six-pit, four-seed Kalah game."
  defstruct player_1_pits: [],
            player_2_pits: [],
            player_1_store: 0,
            player_2_store: 0,
            current_player: 1

  def new do
    %__MODULE__{player_1_pits: List.duplicate(4, 6), player_2_pits: List.duplicate(4, 6)}
  end
end
