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

  @impl true
  def render(assigns) do
    ~H"""
    <main>
      <header>
        <p class="eyebrow">THE CLASSIC SEED-SOWING GAME</p><h1>Kalah</h1>
      </header>
      <GameComponents.welcome :if={is_nil(@game)} />
      <GameComponents.board :if={@game} game={@game} />
    </main>
    """
  end
end
