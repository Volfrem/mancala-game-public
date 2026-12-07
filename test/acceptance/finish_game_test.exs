defmodule MancalaWeb.FinishGameTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint MancalaWeb.Endpoint

  test "a game ending with a capture shows the final score and accepts no more moves" do
    {:ok, view, _html} = live(build_conn(), "/")
    view |> element("#start-game") |> render_click()

    for {player, pit} <- [{1, 3}, {1, 6}, {2, 2}, {2, 3}, {1, 1}, {2, 4}, {1, 1}, {2, 5}, {1, 3}] do
      view |> element("#player-#{player}-pit-#{pit} button:not([disabled])") |> render_click()
    end

    refute has_element?(view, "#game-result")
    view |> element("#player-2-pit-6 button:not([disabled])") |> render_click()

    assert has_element?(view, "#game-result", "Player 1 wins!")
    assert has_element?(view, "#game-result", "Player 1: 40")
    assert has_element?(view, "#game-result", "Player 2: 8")
    refute has_element?(view, "#current-player")
    refute has_element?(view, ".pit button:not([disabled])")

    counts = view |> render() |> LazyHTML.from_document() |> LazyHTML.query(".pit strong")
    assert Enum.count(counts) == 12
    assert LazyHTML.text(counts) == String.duplicate("0", 12)

    before_attempt = render(view)
    render_click(view, "sow", %{"player" => "1", "pit" => "1"})
    render_click(view, "sow", %{"player" => "2", "pit" => "6"})
    assert render(view) == before_attempt
  end

  test "equal final scores show a draw" do
    {:ok, view, _html} = live(build_conn(), "/")
    view |> element("#start-game") |> render_click()

    moves = [
      {1, 6},
      {2, 3},
      {1, 1},
      {2, 2},
      {2, 5},
      {1, 2},
      {2, 1},
      {1, 1},
      {2, 4},
      {1, 6},
      {1, 2},
      {2, 3},
      {1, 1},
      {2, 6}
    ]

    for {player, pit} <- moves do
      view |> element("#player-#{player}-pit-#{pit} button:not([disabled])") |> render_click()
    end

    assert has_element?(view, "#game-result", "Draw!")
    assert has_element?(view, "#game-result", "Player 1: 24")
    assert has_element?(view, "#game-result", "Player 2: 24")
  end
end
