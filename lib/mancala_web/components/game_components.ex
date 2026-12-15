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

  attr(:details_id, :string, required: true)
  attr(:open, :boolean, default: false)

  def rules(assigns) do
    ~H"""
    <details id={@details_id} class="kalah-rules" open={@open}>
      <summary>How to play</summary>
      <dl>
        <dt>Goal</dt>
        <dd>Finish with the most seeds in your store.</dd>
        <dt>Setup</dt>
        <dd>
          Each player owns six pits and one store: the pits on their side and the store at the
          end of their row in the sowing direction. Start with four seeds in each pit and both stores empty.
          Player 1 goes first.
        </dd>
        <dt>Sow seeds</dt>
        <dd>
          Pick a nonempty pit on your side. Starting at the next position, drop one seed at a
          time counterclockwise. Include your own store, skip your opponent’s store, and keep
          going around the board if you still have seeds to drop.
        </dd>
        <dt>Extra turn</dt>
        <dd>
          If the last seed lands in your store, take another turn unless the game has ended.
          Otherwise, play passes to the other player.
        </dd>
        <dt>Capture</dt>
        <dd>
          If the last seed lands in an empty pit on your side and the opposite pit contains seeds,
          move the landing seed and all seeds in the pit directly across from it into your store.
        </dd>
        <dt>Game end</dt>
        <dd>
          After sowing and any capture, the game ends if either player’s six pits are empty.
          Each player collects any seeds still on their side into their own store. The higher
          score wins. Equal scores are a draw.
        </dd>
      </dl>
    </details>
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
        <.store player={2} count={@game.player_2_store} id_prefix={@id_prefix} />
        <div class="rows">
          <section class="player" aria-label="Player 2 pits">
            <ol class="pits reverse">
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
            <ol class="pits">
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
        <.store player={1} count={@game.player_1_store} id_prefix={@id_prefix} />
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
      <span class="well-label" aria-hidden="true">Pit {@index}<strong>{@count}</strong></span>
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
        <.seed_pile count={@count} />
      </button>
      <div :if={not @interactive} class="pit-content">
        <.seed_pile count={@count} />
      </div>
    </li>
    """
  end

  attr(:player, :integer, required: true)
  attr(:count, :integer, required: true)
  attr(:id_prefix, :string, required: true)

  defp store(assigns) do
    ~H"""
    <div
      id={"#{@id_prefix}player-#{@player}-store"}
      class={"store store-#{@player}"}
      role="group"
      aria-label={"Player #{@player} store: #{@count} seeds"}
    >
      <span class="well-label" aria-hidden="true">
        Player {@player} store<strong>{@count}</strong>
      </span>
      <div class="store-well"><.seed_pile count={@count} /></div>
    </div>
    """
  end

  attr(:count, :integer, required: true)

  defp seed_pile(assigns) do
    ~H"""
    <span class="seed-pile" aria-hidden="true">
      <span :for={_ <- List.duplicate(:seed, min(@count, 6))} class="seed"></span>
    </span>
    """
  end
end
