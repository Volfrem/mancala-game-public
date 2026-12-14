defmodule Mix.Tasks.Security.Scan do
  use Mix.Task

  @shortdoc "Scan source, Hex dependencies, and a fresh Docker runtime image"
  @default_directory "tmp/security-reports"
  @reports ~w(source.sarif dependencies.json image.json)
  @trivy ["--config", "security/trivy.yaml"]
  @flags ~w(--scanners vuln --list-all-pkgs --no-progress --exit-code 0 --ignorefile security/trivy.ignore --format json)

  @impl Mix.Task
  def run([]), do: run([@default_directory])

  def run([directory]) do
    case collect(directory, &System.cmd/3) do
      :ok -> Mix.Task.run("security.check", [directory])
      {:error, reason} -> Mix.raise("Scan incomplete: #{reason}", exit_status: 2)
    end
  end

  def run(_args), do: Mix.raise("Usage: mix security.scan [REPORT_DIRECTORY]", exit_status: 2)

  @doc false
  def collect(directory, command) do
    directory = Path.expand(directory)
    File.mkdir_p!(directory)

    for name <- @reports do
      case File.rm(Path.join(directory, name)) do
        :ok ->
          :ok

        {:error, :enoent} ->
          :ok

        {:error, reason} ->
          raise File.Error, reason: reason, action: "clear stale report", path: name
      end
    end

    source = Path.join(directory, "source.sarif")
    dependencies = Path.join(directory, "dependencies.json")

    with {:ok, sarif} <-
           execute(
             command,
             "Sobelow",
             "sobelow",
             ~w(--private --strict --no-config --format sarif),
             []
           ),
         :ok <- File.write!(source, sarif),
         :ok <- trivy(command, "Trivy Hex scan", ["fs"], dependencies, "mix.lock") do
      scan_image(command, Path.join(directory, "image.json"))
    end
  rescue
    error in [File.Error] -> {:error, Exception.message(error)}
  end

  defp scan_image(command, report) do
    tag = "mancala-security-scan:" <> Base.encode16(:crypto.strong_rand_bytes(16), case: :lower)

    with :ok <-
           perform(command, "Docker runtime build", "docker", [
             "build",
             "--pull",
             "--target",
             "runtime",
             "--tag",
             tag,
             "."
           ]) do
      try do
        trivy(command, "Trivy runtime image scan", ~w(image --image-src docker), report, tag)
      after
        case perform(command, "Docker scan image cleanup", "docker", ["image", "rm", tag]) do
          :ok -> :ok
          {:error, reason} -> Mix.shell().error(reason)
        end
      end
    end
  end

  defp trivy(command, label, mode, report, target) do
    args = @trivy ++ mode ++ @flags ++ ["--output", report, target]

    case perform(command, label, "trivy", args) do
      :ok ->
        :ok

      {:error, _} = error ->
        File.rm(report)
        error
    end
  end

  defp perform(command, label, program, args) do
    case execute(command, label, program, args,
           into: IO.stream(:stdio, :line),
           stderr_to_stdout: true
         ) do
      {:ok, _stream} -> :ok
      {:error, _} = error -> error
    end
  end

  defp execute(command, label, program, args, options) do
    case command.(program, args, options) do
      {output, 0} -> {:ok, output}
      {_, status} -> {:error, "#{label} exited with status #{status}"}
    end
  rescue
    _ in ErlangError ->
      {:error, "could not start #{label}; check that #{program} is installed and on PATH"}
  end
end
