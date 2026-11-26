defmodule MancalaWeb.RouterTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  @endpoint MancalaWeb.Endpoint

  test "the game server does not expose Storybook" do
    assert get(build_conn(), "/storybook").status == 404
    assert get(build_conn(), "/board").status == 404
  end
end
