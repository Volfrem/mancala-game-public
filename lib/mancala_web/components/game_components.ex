defmodule MancalaWeb.GameComponents do
  use MancalaWeb, :html

  def welcome(assigns) do
    ~H"""
    <section id="welcome" class="welcome" aria-labelledby="welcome-title">
      <h2 id="welcome-title">A board for two.</h2>
      <p>Share a device with a friend or play the computer.</p>
      <button id="start-game" class="btn btn-primary" phx-click="start">Start a new game
      <span aria-hidden="true">→</span></button>
      <button id="start-computer-game" class="btn mt-2 sm:mt-0" phx-click="start-computer">
        Play against the computer
      </button>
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
  attr(:move_version, :integer, default: 0)
  attr(:move_trace, :list, default: [])
  attr(:motion, :string, default: "system", values: ["system", "reduced"])

  attr(:mode, :atom, default: :local, values: [:local, :computer])

  def board(assigns) do
    ~H"""
    <section
      id={@id_prefix <> "game"}
      aria-label="Kalah game board"
      phx-hook={(@interactive or @move_trace != []) && "BoardMotion"}
      data-move-version={@move_version}
      data-move-trace={Jason.encode!(@move_trace)}
      data-motion={@motion}
      data-interactive={to_string(@interactive)}
      data-computer-turn={
        to_string(
          @interactive and @mode == :computer and @game.current_player == 2 and is_nil(@game.result)
        )
      }
    >
      <p
        :if={is_nil(@game.result)}
        id={@id_prefix <> "current-player"}
        class="current-player"
        role="status"
        tabindex={@mode == :computer && "-1"}
      >
        {turn_status(@game, @mode)}
      </p>
      <div :if={@game.result} id={@id_prefix <> "game-result"} class="current-player" role="status">
        <p>{result_status(@game.result, @mode)}</p>
        <p>
          Final score — {side_name(1, @mode)}: {@game.player_1_store} · {side_name(2, @mode)}: {@game.player_2_store}
        </p>
      </div>
      <div class="board">
        <.store
          player={2}
          name={side_name(2, @mode)}
          count={@game.player_2_store}
          id_prefix={@id_prefix}
        />
        <div class="rows">
          <section class="player" aria-label={side_name(2, @mode) <> " pits"}>
            <ol class="pits reverse">
              <.pit
                :for={{count, index} <- Enum.with_index(@game.player_2_pits, 1)}
                move_version={@move_version}
                player={2}
                name={side_name(2, @mode)}
                index={index}
                count={count}
                id_prefix={@id_prefix}
                interactive={@interactive}
                selectable={
                  is_nil(@game.result) and @game.current_player == 2 and count > 0 and @mode == :local
                }
              />
            </ol>
          </section>
          <section class="player" aria-label={side_name(1, @mode) <> " pits"}>
            <ol class="pits">
              <.pit
                :for={{count, index} <- Enum.with_index(@game.player_1_pits, 1)}
                move_version={@move_version}
                player={1}
                name={side_name(1, @mode)}
                index={index}
                count={count}
                id_prefix={@id_prefix}
                interactive={@interactive}
                selectable={is_nil(@game.result) and @game.current_player == 1 and count > 0}
              />
            </ol>
          </section>
        </div>
        <.store
          player={1}
          name={side_name(1, @mode)}
          count={@game.player_1_store}
          id_prefix={@id_prefix}
        />
        <div
          id={@id_prefix <> "motion-layer"}
          class="motion-layer"
          phx-update="ignore"
          aria-hidden="true"
        >
        </div>
      </div>
      <details :if={@move_trace != []} id={@id_prefix <> "move-details"} class="move-details">
        <summary>Last move</summary>
        <ol>
          <li :for={step <- @move_trace}>{describe_step(step, @mode)}</li>
        </ol>
      </details>
      <button
        :if={not @interactive and @move_trace != []}
        type="button"
        class="btn btn-sm mt-4"
        data-motion-preview
      >
        Preview move
      </button>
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

  defp describe_step(%{kind: :sow, from: from, drops: drops}, mode) do
    "Sow from #{well_name(from, mode)}: " <> Enum.map_join(drops, " → ", &well_name(&1.to, mode))
  end

  defp describe_step(%{kind: kind, transfers: transfers}, mode) do
    heading = if kind == :capture, do: "Capture: ", else: "Final sweep: "

    heading <>
      Enum.map_join(transfers, "; ", fn %{from: from, to: to, count: count} ->
        "#{count} #{if count == 1, do: "seed", else: "seeds"} from #{well_name(from, mode)} to #{well_name(to, mode)}"
      end)
  end

  defp well_name("player-" <> well, mode) do
    [player, position] = String.split(well, "-", parts: 2)
    side_name(String.to_integer(player), mode) <> " " <> String.replace(position, "-", " ")
  end

  defp side_name(1, :computer), do: "You"
  defp side_name(2, :computer), do: "Computer"
  defp side_name(player, :local), do: "Player #{player}"

  defp result_status({:winner, 1}, :computer), do: "You win!"
  defp result_status({:winner, player}, mode), do: "#{side_name(player, mode)} wins!"
  defp result_status(:draw, _mode), do: "Draw!"

  defp turn_status(%{current_player: 1, extra_turn_streak: 0}, :computer), do: "Your turn"

  defp turn_status(%{current_player: player, extra_turn_streak: 0}, mode),
    do: "#{side_name(player, mode)}’s turn"

  defp turn_status(%{current_player: player, extra_turn_streak: 1}, mode),
    do: "#{side_name(player, mode)} earned an extra turn"

  defp turn_status(%{current_player: player, extra_turn_streak: streak}, mode),
    do: "#{side_name(player, mode)} earned another extra turn (#{streak} in a row)"

  attr(:player, :integer, required: true)
  attr(:name, :string, required: true)
  attr(:index, :integer, required: true)
  attr(:count, :integer, required: true)
  attr(:id_prefix, :string, required: true)
  attr(:interactive, :boolean, required: true)
  attr(:selectable, :boolean, required: true)
  attr(:move_version, :integer, required: true)

  defp pit(assigns) do
    assigns =
      assign(
        assigns,
        :label,
        "#{assigns.name} pit #{assigns.index}: #{assigns.count} seeds"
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
        phx-value-version={@move_version}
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
  attr(:name, :string, required: true)
  attr(:count, :integer, required: true)
  attr(:id_prefix, :string, required: true)

  defp store(assigns) do
    ~H"""
    <div
      id={"#{@id_prefix}player-#{@player}-store"}
      class={"store store-#{@player}"}
      role="group"
      aria-label={"#{@name} store: #{@count} seeds"}
    >
      <span class="well-label" aria-hidden="true">
        {@name} store<strong>{@count}</strong>
      </span>
      <div class="store-well"><.seed_pile count={@count} /></div>
    </div>
    """
  end

  attr(:count, :integer, required: true)

  defp seed_pile(assigns) do
    visible_limit = 6
    assigns = assign(assigns, visible_limit: visible_limit)

    ~H"""
    <span
      class={["seed-pile", @count > @visible_limit && "seed-pile--heaped"]}
      data-count={@count}
      data-visible-limit={@visible_limit}
      aria-hidden="true"
    >
      <span :for={_ <- List.duplicate(:seed, min(@count, @visible_limit))} class="seed"></span>
    </span>
    """
  end
end
