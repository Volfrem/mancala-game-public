defmodule MancalaWeb.StorybookTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  import Phoenix.LiveViewTest
  @endpoint MancalaWeb.StorybookEndpoint

  test "component stories are available" do
    for path <- ["/welcome", "/board"] do
      conn = get(build_conn(), path)
      assert html_response(conn, 200) =~ "storybook"
    end
  end

  test "initial board story renders the same board as the game" do
    {:ok, view, _html} = live(build_conn(), "/iframe/board?variation_id=initial")
    assert has_element?(view, "#current-player", "Player 1’s turn")
    assert has_element?(view, "#player-1-store strong", "0")
    assert has_element?(view, "#player-2-pit-6 strong", "4")
  end
end
