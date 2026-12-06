defmodule MancalaWeb.ExtraTurnTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint MancalaWeb.Endpoint

  test "consecutive store-ending moves grant extra turns until a pit-ending move" do
    {:ok, view, _html} = live(build_conn(), "/")
    view |> element("#start-game") |> render_click()
    refute has_element?(view, "#current-player", "extra turn")

    view |> element("#player-1-pit-5 button") |> render_click()
    view |> element("#player-2-pit-3 button") |> render_click()

    assert has_element?(view, "#current-player", "Player 2 earned an extra turn")
    assert has_element?(view, "#player-2-store strong", "1")
    assert has_element?(view, "#player-2-pit-2 button:not([disabled])")
    assert has_element?(view, "#player-1-pit-1 button[disabled]")

    view |> element("#player-2-pit-2 button") |> render_click()

    assert has_element?(view, "#current-player", "Player 2 earned another extra turn")
    assert has_element?(view, "#player-2-store strong", "2")

    view |> element("#player-2-pit-1 button") |> render_click()

    assert has_element?(view, "#current-player", "Player 1’s turn")
    refute has_element?(view, "#current-player", "extra turn")
    assert has_element?(view, "#player-1-pit-1 button:not([disabled])")
  end
end
