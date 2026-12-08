defmodule MancalaWeb.ReadRulesTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint MancalaWeb.Endpoint

  test "the opening screen provides the selected Kalah rules" do
    {:ok, view, _html} = live(build_conn(), "/")
    assert has_element?(view, "#welcome")
    assert has_element?(view, "details#kalah-rules:not([open]) > summary", "How to play")

    for rule <- [
          "most seeds in your store",
          "six pits and one store",
          "four seeds in each pit",
          "Player 1 goes first",
          "counterclockwise",
          "skip your opponent’s store",
          "take another turn",
          "empty pit on your side",
          "opposite pit contains seeds",
          "either player’s six pits are empty",
          "their own store",
          "draw"
        ] do
      assert has_element?(view, "#kalah-rules", rule)
    end
  end

  test "rules remain available as the game progresses" do
    {:ok, view, _html} = live(build_conn(), "/")
    view |> element("#start-game") |> render_click()
    view |> element("#player-1-pit-3 button") |> render_click()

    assert has_element?(view, "#game")
    assert has_element?(view, "#current-player", "Player 1 earned an extra turn")
    assert has_element?(view, "#kalah-rules > summary", "How to play")
  end
end
