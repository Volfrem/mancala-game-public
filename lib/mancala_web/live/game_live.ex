defmodule MancalaWeb.GameLive do
  use MancalaWeb, :live_view
  alias Mancala.Game
  alias MancalaWeb.GameComponents
  @impl true
  def mount(_params, _session, socket), do: {:ok, assign(socket, :game, nil)}

  @impl true
  def handle_event("start", _params, %{assigns: %{game: nil}} = socket) do
    {:noreply, assign(socket, :game, Game.new())}
  end

  def handle_event("start", _params, socket), do: {:noreply, socket}

  def handle_event("play-again", _params, %{assigns: %{game: %Game{result: result}}} = socket)
      when not is_nil(result) do
    {:noreply, assign(socket, :game, Game.new())}
  end

  def handle_event("play-again", _params, socket), do: {:noreply, socket}

  def handle_event(
        "sow",
        %{"player" => player, "pit" => pit},
        %{assigns: %{game: %Game{} = game}} = socket
      )
      when player in ["1", "2"] and pit in ["1", "2", "3", "4", "5", "6"] do
    {:noreply,
     assign(socket, :game, Game.sow(game, String.to_integer(player), String.to_integer(pit)))}
  end

  def handle_event("sow", _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <main>
      <header>
        <p class="eyebrow">THE CLASSIC SEED-SOWING GAME</p><h1>Kalah</h1>
      </header>
      <GameComponents.rules details_id="kalah-rules" />
      <GameComponents.welcome :if={is_nil(@game)} />
      <GameComponents.board :if={@game} game={@game} interactive />
    </main>
    """
  end
end
