defmodule MancalaWeb.GameComponents do
  use MancalaWeb, :html

  def welcome(assigns) do
    ~H"""
    <section id="welcome" class="welcome" aria-labelledby="welcome-title">
      <h2 id="welcome-title">A board for two.</h2>
      <p>Share a device and start with 48 seeds, twelve pits, and two empty stores.</p>
      <button id="start-game" class="btn btn-primary" phx-click="start">Start a new game
      <span aria-hidden="true">→</span></button>
    </section>
    """
  end

  attr(:game, Mancala.Game, required: true)

  def board(assigns) do
    ~H"""
    <section id="game" aria-label="Kalah game board">
      <p id="current-player" role="status">Player {@game.current_player}’s turn</p>
      <div class="board">
        <div id="player-2-store" class="store">
          <span>Player 2 store</span><strong>{@game.player_2_store}</strong>
        </div>
        <div class="rows">
          <section class="player" aria-label="Player 2 pits">
            <h2>Player 2</h2><ol class="pits reverse">
              <li
                :for={{count, index} <- Enum.with_index(@game.player_2_pits, 1)}
                id={"player-2-pit-#{index}"}
                class="pit"
                aria-label={"Player 2 pit #{index}: #{count} seeds"}
              >
                <span>Pit {index}</span><strong>{count}</strong>
              </li>
            </ol>
          </section>
          <section class="player" aria-label="Player 1 pits">
            <h2>Player 1</h2><ol class="pits">
              <li
                :for={{count, index} <- Enum.with_index(@game.player_1_pits, 1)}
                id={"player-1-pit-#{index}"}
                class="pit"
                aria-label={"Player 1 pit #{index}: #{count} seeds"}
              >
                <span>Pit {index}</span><strong>{count}</strong>
              </li>
            </ol>
          </section>
        </div>
        <div id="player-1-store" class="store">
          <span>Player 1 store</span><strong>{@game.player_1_store}</strong>
        </div>
      </div>
      <p class="caption">6 pits per player · 4 seeds per pit</p>
    </section>
    """
  end
end
