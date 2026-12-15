defmodule MancalaWeb.BoardGraphicsTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint MancalaWeb.Endpoint

  test "pit and store labels and counts sit outside their stone wells" do
    {:ok, view, _} = live(build_conn(), "/")
    view |> element("#start-game") |> render_click()

    for player <- [1, 2] do
      assert has_element?(view, "#player-#{player}-pit-1 > .well-label strong", "4")
      assert has_element?(view, "#player-#{player}-store > .well-label strong", "0")
      refute has_element?(view, "#player-#{player}-pit-1 button .well-label")
      refute has_element?(view, "#player-#{player}-store .store-well .well-label")
    end
  end

  test "seed markers, counts and labels follow sowing, captures and the final sweep" do
    {:ok, view, _} = live(build_conn(), "/")
    view |> element("#start-game") |> render_click()
    assert_pile(view, "player-1-pit-5", 4, 4)
    assert_pile(view, "player-1-store", 0, 0)

    assert has_element?(
             view,
             "#player-1-pit-5 button[aria-label='Player 1 pit 5: 4 seeds']:not([disabled])"
           )

    assert has_element?(view, "#player-2-pit-5 button[disabled]")
    refute has_element?(view, ".pit .play-marker")

    moves = [{1, 3}, {1, 6}, {2, 2}, {2, 3}, {1, 1}, {2, 4}, {1, 1}, {2, 5}, {1, 3}, {2, 6}]

    for {player, pit} <- moves do
      view |> element("#player-#{player}-pit-#{pit} button") |> render_click()
    end

    assert has_element?(view, "#game-result", "Player 1 wins!")
    assert has_element?(view, "#player-1-store[aria-label='Player 1 store: 40 seeds']")
    assert_pile(view, "player-1-store", 40, 6)
    assert_pile(view, "player-2-store", 8, 6)
    refute has_element?(view, ".pit .seed")
    refute has_element?(view, ".pit button:not([disabled])")

    view |> element("#play-again") |> render_click()

    for {player, pit} <- [{1, 5}, {2, 1}, {1, 1}] do
      view |> element("#player-#{player}-pit-#{pit} button") |> render_click()
    end

    assert_pile(view, "player-1-pit-5", 0, 0)
    assert_pile(view, "player-2-pit-2", 0, 0)
    assert_pile(view, "player-1-store", 8, 6)
  end

  defp assert_pile(view, id, count, markers) do
    html = view |> render() |> LazyHTML.from_document()
    assert html |> LazyHTML.query("##{id} strong") |> LazyHTML.text() == to_string(count)

    assert html |> LazyHTML.query("##{id} .seed-pile[aria-hidden=true] .seed") |> Enum.count() ==
             markers
  end
end
