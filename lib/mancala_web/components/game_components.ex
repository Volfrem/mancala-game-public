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
  attr(:interactive, :boolean, default: false)
  attr(:id_prefix, :string, default: "")

  def board(assigns) do
    ~H"""
    <section id={@id_prefix <> "game"} aria-label="Kalah game board">
      <p
        :if={is_nil(@game.result)}
        id={@id_prefix <> "current-player"}
        class="current-player"
        role="status"
      >
        {turn_status(@game)}
      </p>
      <div :if={@game.result} id={@id_prefix <> "game-result"} class="current-player" role="status">
        <p>{result_status(@game.result)}</p>
        <p>Final score — Player 1: {@game.player_1_store} · Player 2: {@game.player_2_store}</p>
      </div>
      <div class="board">
        <div id={@id_prefix <> "player-2-store"} class="store">
          <span>Player 2 store</span><strong>{@game.player_2_store}</strong>
        </div>
        <div class="rows">
          <section class="player" aria-label="Player 2 pits">
            <h2>Player 2</h2><ol class="pits reverse">
              <.pit
                :for={{count, index} <- Enum.with_index(@game.player_2_pits, 1)}
                player={2}
                index={index}
                count={count}
                id_prefix={@id_prefix}
                interactive={@interactive}
                selectable={@game.current_player == 2 and count > 0}
              />
            </ol>
          </section>
          <section class="player" aria-label="Player 1 pits">
            <h2>Player 1</h2><ol class="pits">
              <.pit
                :for={{count, index} <- Enum.with_index(@game.player_1_pits, 1)}
                player={1}
                index={index}
                count={count}
                id_prefix={@id_prefix}
                interactive={@interactive}
                selectable={@game.current_player == 1 and count > 0}
              />
            </ol>
          </section>
        </div>
        <div id={@id_prefix <> "player-1-store"} class="store">
          <span>Player 1 store</span><strong>{@game.player_1_store}</strong>
        </div>
      </div>
      <p :if={@interactive and is_nil(@game.result)} class="caption">
        Choose a nonempty pit on your side to sow its seeds.
      </p>
      <button
        :if={@interactive and not is_nil(@game.result)}
        id={@id_prefix <> "play-again"}
        type="button"
        class="btn btn-primary mt-4"
        phx-click="play-again"
      >
        Play again
      </button>
    </section>
    """
  end

  defp result_status({:winner, player}), do: "Player #{player} wins!"
  defp result_status(:draw), do: "Draw!"

  defp turn_status(%{current_player: player, extra_turn_streak: 0}),
    do: "Player #{player}’s turn"

  defp turn_status(%{current_player: player, extra_turn_streak: 1}),
    do: "Player #{player} earned an extra turn"

  defp turn_status(%{current_player: player, extra_turn_streak: streak}),
    do: "Player #{player} earned another extra turn (#{streak} in a row)"

  attr(:player, :integer, required: true)
  attr(:index, :integer, required: true)
  attr(:count, :integer, required: true)
  attr(:id_prefix, :string, required: true)
  attr(:interactive, :boolean, required: true)
  attr(:selectable, :boolean, required: true)

  defp pit(assigns) do
    assigns =
      assign(
        assigns,
        :label,
        "Player #{assigns.player} pit #{assigns.index}: #{assigns.count} seeds"
      )

    ~H"""
    <li id={"#{@id_prefix}player-#{@player}-pit-#{@index}"} class="pit" aria-label={@label}>
      <button
        :if={@interactive}
        type="button"
        class="pit-content"
        aria-label={@label}
        disabled={not @selectable}
        phx-click={@selectable && "sow"}
        phx-value-player={@player}
        phx-value-pit={@index}
      >
        <span>Pit {@index}</span><strong>{@count}</strong>
      </button>
      <div :if={not @interactive} class="pit-content">
        <span>Pit {@index}</span><strong>{@count}</strong>
      </div>
    </li>
    """
  end
end
