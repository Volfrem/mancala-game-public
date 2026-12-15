defmodule MancalaWeb.MoveAnimationTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint MancalaWeb.Endpoint

  test "the board publishes the move and rejects a queued click from the prior turn even on an extra turn" do
    {:ok, view, _} = live(build_conn(), "/")
    view |> element("#start-game") |> render_click()
    assert has_element?(view, "#game[data-move-version='0']")

    view |> element("#player-1-pit-3 button") |> render_click()
    assert has_element?(view, "#game[data-move-version='1']")
    assert has_element?(view, "#move-details", "Player 1 pit 3")
    assert has_element?(view, "#current-player", "Player 1 earned an extra turn")

    render_click(view, "sow", %{"player" => "1", "pit" => "1", "version" => "0"})
    assert has_element?(view, "#game[data-move-version='1']")
    assert has_element?(view, "#player-1-pit-1 strong", "4")

    view |> element("#player-1-pit-1 button") |> render_click()
    assert has_element?(view, "#game[data-move-version='2']")
    assert has_element?(view, "#player-1-pit-1 strong", "0")
  end
end
