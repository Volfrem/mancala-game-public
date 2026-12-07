defmodule MancalaWeb.CaptureSeedsTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint MancalaWeb.Endpoint

  test "capturing moves both pits' seeds to the mover's store and passes play" do
    {:ok, view, _html} = live(build_conn(), "/")
    view |> element("#start-game") |> render_click()
    view |> element("#player-1-pit-5 button") |> render_click()
    view |> element("#player-2-pit-1 button") |> render_click()

    assert has_element?(view, "#player-1-pit-5 strong", "0")
    assert has_element?(view, "#player-2-pit-2 strong", "6")

    view |> element("#player-1-pit-1 button") |> render_click()

    assert has_element?(view, "#player-1-pit-5 strong", "0")
    assert has_element?(view, "#player-2-pit-2 strong", "0")
    assert has_element?(view, "#player-2-pit-5 strong", "5")
    assert has_element?(view, "#player-1-store strong", "8")
    assert has_element?(view, "#player-2-store strong", "0")
    assert has_element?(view, "#current-player", "Player 2’s turn")
    assert has_element?(view, "#player-2-pit-2 button[disabled]")
    assert has_element?(view, "#player-2-pit-5 button:not([disabled])")
  end
end
