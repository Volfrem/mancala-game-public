defmodule MancalaWeb.StartGameTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest
  @endpoint MancalaWeb.Endpoint
  test "two players start a game and can read every initial count" do
    {:ok, view, _html} = live(build_conn(), "/")
    assert has_element?(view, "#start-game", "Start a new game")
    refute has_element?(view, "#game")
    view |> element("#start-game") |> render_click()
    refute has_element?(view, "#start-game")
    assert has_element?(view, "#current-player", "Player 1’s turn")

    for player <- 1..2 do
      assert has_element?(view, "#player-#{player}-store span", "Player #{player} store")
      assert has_element?(view, "#player-#{player}-store strong", "0")

      for pit <- 1..6 do
        assert has_element?(
                 view,
                 "#player-#{player}-pit-#{pit}[aria-label='Player #{player} pit #{pit}: 4 seeds'] strong",
                 "4"
               )
      end
    end

    assert view
           |> render()
           |> LazyHTML.from_document()
           |> LazyHTML.query(".pit")
           |> Enum.count() == 12
  end
end
