defmodule MancalaWeb.AssetsTest do
  use ExUnit.Case, async: true
  import Phoenix.ConnTest
  @endpoint MancalaWeb.Endpoint

  test "serves the modules and styles needed by the browser" do
    for path <- ["/assets/js/app.js", "/assets/css/app.css", "/assets/js/storybook.js"] do
      conn = get(build_conn(), path)
      assert conn.status == 200, "Could not load #{path}"
      assert byte_size(conn.resp_body) > 0
    end
  end
end
