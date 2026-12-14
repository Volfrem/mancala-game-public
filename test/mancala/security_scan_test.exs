defmodule Mix.Tasks.Security.ScanTest do
  use ExUnit.Case, async: true

  @moduletag :tmp_dir

  test "a failed scanner cannot reuse stale reports", %{tmp_dir: dir} do
    for name <- ~w(source.sarif dependencies.json image.json) do
      File.write!(Path.join(dir, name), "stale")
    end

    command = fn "sobelow", _args, _options -> {"partial report", 3} end
    assert {:error, "Sobelow exited with status 3"} = invoke(dir, command)
    assert File.ls!(dir) == []
  end

  test "a failed image scan removes only the image tag created for that run", %{tmp_dir: dir} do
    test = self()

    command = fn
      "sobelow", _args, _options ->
        {"source report", 0}

      "trivy", ["--config", _, "fs" | _], _options ->
        {"", 0}

      "docker", ["build", "--pull", "--target", "runtime", "--tag", tag, "."], _options ->
        send(test, {:built, tag})
        {"", 0}

      "trivy", ["--config", _, "image", "--image-src", "docker" | args], _options ->
        send(test, {:scanned, List.last(args)})
        File.write!(Path.join(dir, "image.json"), "partial")
        {"", 3}

      "docker", ["image", "rm", tag], _options ->
        send(test, {:removed, tag})
        {"", 0}
    end

    assert {:error, "Trivy runtime image scan exited with status 3"} = invoke(dir, command)
    assert_received {:built, "mancala-security-scan:" <> _ = tag}
    assert_received {:scanned, ^tag}
    assert_received {:removed, ^tag}
    refute File.exists?(Path.join(dir, "image.json"))
  end

  defp invoke(dir, command), do: apply(Mix.Tasks.Security.Scan, :collect, [dir, command])
end
