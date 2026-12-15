defmodule MancalaWeb.StorybookTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest
  @endpoint MancalaWeb.StorybookEndpoint

  test "component stories are available" do
    for path <- ["/welcome", "/board", "/rules"] do
      conn = get(build_conn(), path)
      assert html_response(conn, 200) =~ "storybook"
    end
  end

  test "rules story shows the collapsed and expanded states together" do
    conn = get(build_conn(), "/rules")
    html = conn |> html_response(200) |> LazyHTML.from_document()

    assert Enum.count(LazyHTML.query(html, "#rules-collapsed:not([open]) > summary")) == 1
    assert Enum.count(LazyHTML.query(html, "#rules-expanded[open] > summary")) == 1
  end

  test "initial board story renders the same board as the game" do
    {:ok, view, _html} = live(build_conn(), "/iframe/board?variation_id=initial")
    assert has_element?(view, "#current-player", "Player 1’s turn")
    assert has_element?(view, "#player-1-store strong", "0")
    assert has_element?(view, "#player-2-pit-6 strong", "4")
  end

  test "board variations can appear together without duplicate IDs" do
    conn = get(build_conn(), "/board")

    boards =
      conn
      |> html_response(200)
      |> LazyHTML.from_document()
      |> LazyHTML.query("section[aria-label='Kalah game board']")

    assert Enum.count(boards) == 6

    ids = boards |> LazyHTML.query("[id]") |> LazyHTML.attribute("id")
    assert "game" in ids and "after-move-game" in ids
    assert Enum.uniq(ids) == ids

    assert boards |> LazyHTML.query("#extra-turn-current-player") |> LazyHTML.text() =~
             "Player 1 earned an extra turn"
  end

  test "capture preview shows the captured seeds in the mover's store" do
    {:ok, view, _html} = live(build_conn(), "/iframe/board?variation_id=after_capture")
    assert has_element?(view, "#after-capture-player-1-store strong", "8")
    assert has_element?(view, "#after-capture-player-1-pit-5 strong", "0")
    assert has_element?(view, "#after-capture-player-2-pit-2 strong", "0")
  end

  test "motion stories offer the same move details with and without animation" do
    for {scenario, phase} <- [
          {"sowing", "Sow from"},
          {"capture", "Capture:"},
          {"sweep", "Final sweep:"}
        ],
        mode <- ["system", "reduced"] do
      id = "#{scenario}_#{mode}"
      {:ok, view, _html} = live(build_conn(), "/iframe/board_motion?variation_id=#{id}")
      assert has_element?(view, "##{id}-game[data-motion='#{mode}'] [data-motion-preview]")
      assert has_element?(view, "##{id}-move-details li", phase)
    end
  end

  test "a crowded well retains its exact count and an empty well has no seeds" do
    {:ok, view, _html} = live(build_conn(), "/iframe/board?variation_id=crowded")
    assert has_element?(view, "#crowded-player-1-pit-2 strong", "19")
    assert has_element?(view, "#crowded-player-1-pit-2 .seed-pile--heaped[aria-hidden=true]")
    refute has_element?(view, "#crowded-player-1-pit-3 .seed-pile--heaped")
    assert has_element?(view, "#crowded-player-1-pit-2 .seed:nth-child(6):last-child")
    refute has_element?(view, "#crowded-player-1-pit-1 .seed")
  end

  test "finished board preview shows the final score" do
    {:ok, view, _html} = live(build_conn(), "/iframe/board?variation_id=finished")
    assert has_element?(view, "#finished-game-result", "Draw!")
    assert has_element?(view, "#finished-game-result", "Player 1: 24")
    assert has_element?(view, "#finished-game-result", "Player 2: 24")
    refute has_element?(view, "#finished-current-player")
  end
end
