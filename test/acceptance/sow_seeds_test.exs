defmodule MancalaWeb.SowSeedsTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint MancalaWeb.Endpoint

  test "players sow from their side and see the turn and counts update" do
    {:ok, view, _html} = live(build_conn(), "/")
    view |> element("#start-game") |> render_click()

    assert has_element?(view, "#player-1-pit-5 button:not([disabled])")
    assert has_element?(view, "#player-2-pit-5 button[disabled]")
    refute has_element?(view, ".store button")
    view |> element("#player-1-pit-5 button") |> render_click()

    assert has_element?(view, "#current-player", "Player 2’s turn")
    assert has_element?(view, "#player-1-pit-5 strong", "0")
    assert has_element?(view, "#player-1-pit-6 strong", "5")
    assert has_element?(view, "#player-1-store strong", "1")
    assert has_element?(view, "#player-2-pit-1 strong", "5")
    assert has_element?(view, "#player-2-pit-2 strong", "5")
    assert has_element?(view, "#player-2-store strong", "0")

    view |> element("#player-2-pit-5 button") |> render_click()

    assert has_element?(view, "#current-player", "Player 1’s turn")
    assert has_element?(view, "#player-1-pit-5 button[disabled]")
    assert has_element?(view, "#player-1-pit-1 strong", "5")
    assert has_element?(view, "#player-1-pit-2 strong", "5")
    assert has_element?(view, "#player-2-store strong", "1")
  end

  test "invalid selections leave the board and turn unchanged even if sent directly" do
    {:ok, view, _html} = live(build_conn(), "/")
    render_click(view, "sow", %{"player" => "1", "pit" => "1"})
    refute has_element?(view, "#game")
    view |> element("#start-game") |> render_click()

    # Neither of these moves refills Player 1's first pit.
    view |> element("#player-1-pit-1 button") |> render_click()
    view |> element("#player-2-pit-1 button") |> render_click()
    assert has_element?(view, "#player-1-pit-1 button[disabled]")
    assert has_element?(view, "#player-1-pit-1 strong", "0")
    before = board_state(view)

    for params <- [
          %{"player" => "1", "pit" => "1"},
          %{"player" => "2", "pit" => "2"},
          %{"player" => "1", "pit" => "store"},
          %{"player" => "1", "pit" => "0"},
          %{"player" => "1", "pit" => "7"},
          %{"player" => "1", "pit" => "2extra"},
          %{"player" => "1"}
        ] do
      render_click(view, "sow", Map.put(params, "version", "2"))
      assert board_state(view) == before
    end
  end

  defp board_state(view) do
    board = view |> render() |> LazyHTML.from_document()

    {
      board |> LazyHTML.query("#current-player, .pit strong, .store strong") |> LazyHTML.text(),
      board |> LazyHTML.query(".pit button:not([disabled])") |> LazyHTML.attribute("aria-label")
    }
  end
end
