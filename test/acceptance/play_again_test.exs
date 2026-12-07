defmodule MancalaWeb.PlayAgainTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint MancalaWeb.Endpoint
  @winning_moves [{1, 3}, {1, 6}, {2, 2}, {2, 3}, {1, 1}, {2, 4}, {1, 1}, {2, 5}, {1, 3}, {2, 6}]

  test "playing again replaces a finished game with a fresh playable board" do
    {:ok, view, _html} = live(build_conn(), "/")
    view |> element("#start-game") |> render_click()
    finish_game(view)
    assert has_element?(view, "#game-result", "Player 1 wins!")

    view |> element("#play-again", "Play again") |> render_click()

    refute has_element?(view, "#game-result")
    refute has_element?(view, "#play-again")
    assert has_element?(view, "#current-player", "Player 1’s turn")
    refute has_element?(view, "#current-player", "extra turn")

    for player <- [1, 2] do
      assert has_element?(view, "#player-#{player}-store strong", "0")

      for pit <- 1..6 do
        selector = "#player-#{player}-pit-#{pit}"
        assert has_element?(view, selector <> " strong", "4")
        enabled = if player == 1, do: ":not([disabled])", else: "[disabled]"
        assert has_element?(view, selector <> " button" <> enabled)
      end
    end

    finish_game(view)
    assert has_element?(view, "#game-result", "Player 1: 40")
    assert has_element?(view, "#game-result", "Player 2: 8")
    assert has_element?(view, "#play-again")
  end

  test "play again is unavailable before the first game and cannot reset an active game" do
    {:ok, view, _html} = live(build_conn(), "/")
    refute has_element?(view, "#play-again")
    render_click(view, "play-again", %{})
    assert has_element?(view, "#start-game")
    refute has_element?(view, "#game")

    view |> element("#start-game") |> render_click()
    view |> element("#player-1-pit-3 button") |> render_click()
    refute has_element?(view, "#play-again")
    render_click(view, "play-again", %{})

    assert has_element?(view, "#current-player", "Player 1 earned an extra turn")
    assert has_element?(view, "#player-1-pit-3 strong", "0")
    assert has_element?(view, "#player-1-store strong", "1")
  end

  defp finish_game(view) do
    for {player, pit} <- @winning_moves do
      view |> element("#player-#{player}-pit-#{pit} button:not([disabled])") |> render_click()
    end
  end
end
