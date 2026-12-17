defmodule MancalaWeb.ComputerGameTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest

  @endpoint MancalaWeb.Endpoint

  test "computer waits for playback and takes its extra turn without accepting human input" do
    {:ok, view, _} = live(build_conn(), "/")
    view |> element("#start-computer-game") |> render_click()
    assert has_element?(view, "#current-player", "Your turn")
    view |> element("#player-1-pit-1 button") |> render_click()
    assert has_element?(view, "#game[data-move-version='1'][data-computer-turn='true']")
    refute has_element?(view, ".pit button:not([disabled])")
    render_click(view, "sow", %{"player" => "2", "pit" => "3", "version" => "1"})
    render_hook(view, "move-played", %{"version" => "0"})
    assert has_element?(view, "#player-2-store strong", "0")
    render_hook(view, "move-played", %{"version" => "1"})
    assert has_element?(view, "#player-2-store strong", "1")
    assert has_element?(view, "#game[data-move-version='2'][data-computer-turn='true']")
    render_hook(view, "move-played", %{"version" => "1"})
    assert has_element?(view, "#game[data-move-version='2']")
    render_hook(view, "move-played", %{"version" => "2"})
    assert has_element?(view, "#game[data-move-version='3'][data-computer-turn='false']")
    assert has_element?(view, "#current-player", "Your turn")
  end

  test "a solo game finishes with all seeds scored and can be replayed" do
    {:ok, view, _} = live(build_conn(), "/")
    view |> element("#start-computer-game") |> render_click()

    final_version =
      Enum.reduce_while(0..199, nil, fn version, _ ->
        cond do
          has_element?(view, "#game-result") ->
            {:halt, version}

          has_element?(view, "#game[data-computer-turn='true']") ->
            render_hook(view, "move-played", %{"version" => to_string(version)})
            {:cont, nil}

          true ->
            pit =
              Enum.find(1..6, &has_element?(view, "#player-1-pit-#{&1} button:not([disabled])"))

            view |> element("#player-1-pit-#{pit} button") |> render_click()
            {:cont, nil}
        end
      end)

    assert is_integer(final_version)
    assert has_element?(view, "#game-result", "Computer:")
    counts = render(view) |> LazyHTML.from_document() |> LazyHTML.query(".store strong")
    assert counts |> Enum.map(&(LazyHTML.text(&1) |> String.to_integer())) |> Enum.sum() == 48
    refute has_element?(view, ".pit .seed")
    refute has_element?(view, ".pit button:not([disabled])")
    render_hook(view, "move-played", %{"version" => to_string(final_version)})
    assert has_element?(view, "#game[data-move-version='#{final_version}']")
    view |> element("#play-again") |> render_click()
    assert has_element?(view, "#current-player", "Your turn")
    assert has_element?(view, "#player-2-store[aria-label='Computer store: 0 seeds']")
    assert has_element?(view, "#player-1-pit-1 strong", "4")
  end
end
