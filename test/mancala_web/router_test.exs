defmodule MancalaWeb.RouterTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  @endpoint MancalaWeb.Endpoint

  test "the game page restricts scripts, objects, and framing" do
    conn = get(build_conn(), "/")
    assert conn.status == 200
    assert [policy] = Plug.Conn.get_resp_header(conn, "content-security-policy")
    directives = policy |> String.split(";") |> Enum.map(&String.trim/1)
    assert "default-src 'self'" in directives
    assert "object-src 'none'" in directives
    assert "frame-ancestors 'none'" in directives
    refute policy =~ "unsafe-inline"
    refute policy =~ "unsafe-eval"
  end

  test "the game server does not expose Storybook" do
    assert get(build_conn(), "/storybook").status == 404
    assert get(build_conn(), "/board").status == 404
  end
end
