defmodule Mix.Tasks.Security.Check do
  use Mix.Task

  @shortdoc "Validate Sobelow and Trivy reports and apply the security policy"
  @blocking ~w(HIGH CRITICAL)
  @severities ~w(UNKNOWN LOW MEDIUM HIGH CRITICAL)

  @impl Mix.Task
  def run([directory]) do
    case evaluate(directory, "mix.lock", "security/exceptions.json") do
      0 -> :ok
      status -> System.halt(status)
    end
  end

  def run(_args), do: Mix.raise("Usage: mix security.check REPORT_DIRECTORY", exit_status: 2)

  @doc false
  def evaluate(directory, lockfile, exceptions_file) do
    exceptions = exceptions_file |> read_json!() |> active_exceptions()

    findings =
      Enum.flat_map(
        [
          {"source.sarif", &source_findings/1},
          {"dependencies.json", &dependency_findings(&1, lockfile)},
          {"image.json", &image_findings/1}
        ],
        fn {filename, parse} ->
          entries = parse.(read_json!(Path.join(directory, filename)))
          IO.puts("#{filename}: #{length(entries)} findings")
          entries
        end
      )

    {blocking, excepted} =
      Enum.reduce(findings, {0, 0}, fn {key, severity, location, detail}, {blocking, excepted} ->
        blocked? = severity in @blocking

        {label, counts} =
          case exceptions do
            %{^key => {reason, expiry}} ->
              {"exception until #{expiry}: #{reason}", {blocking, excepted + 1}}

            _ when blocked? ->
              {"blocking", {blocking + 1, excepted}}

            _ ->
              {"reported", {blocking, excepted}}
          end

        [category, rule | _] = key
        IO.puts("[#{severity}] #{category} #{rule} — #{location}; #{detail} (#{label})")
        if blocked?, do: IO.puts("  Triage key: #{JSON.encode!(key)}")
        counts
      end)

    IO.puts("Totals: #{length(findings)} findings, #{blocking} blocking, #{excepted} excepted.")
    if blocking == 0, do: 0, else: 1
  rescue
    error in [ArgumentError, File.Error, KeyError] ->
      IO.puts(:stderr, "Scan incomplete: #{Exception.message(error)}")
      2
  end

  defp read_json!(path) do
    case path |> File.read!() |> JSON.decode() do
      {:ok, value} -> value
      {:error, _} -> invalid!("#{Path.basename(path)} is not valid JSON")
    end
  end

  defp source_findings(%{
         "version" => "2.1.0",
         "runs" => [
           %{
             "tool" => %{"driver" => %{"name" => "Sobelow"}},
             "invocations" => [_ | _] = runs,
             "results" => results
           }
         ]
       })
       when is_list(results) do
    unless Enum.all?(runs, &match?(%{"executionSuccessful" => true}, &1)) do
      invalid!("source.sarif: Sobelow did not complete successfully")
    end

    Enum.map(results, &source_finding/1)
  end

  defp source_findings(_), do: invalid!("source.sarif: invalid Sobelow report")

  defp source_finding(%{
         "ruleId" => rule,
         "level" => level,
         "message" => %{"text" => message},
         "partialFingerprints" => %{"primaryLocationLineHash" => hash},
         "locations" => [
           %{
             "physicalLocation" => %{
               "artifactLocation" => %{"uri" => path},
               "region" => %{"startLine" => line}
             }
           }
           | _
         ]
       })
       when is_binary(rule) and is_binary(message) and is_binary(hash) and is_binary(path) and
              is_integer(line) and level in ~w(error warning note) do
    severity = %{"error" => "HIGH", "warning" => "MEDIUM", "note" => "LOW"}[level]
    {["source", rule, path, hash], severity, "#{path}:#{line}", message}
  end

  defp source_finding(_), do: invalid!("source.sarif: invalid finding")

  defp dependency_findings(report, lockfile) do
    results = trivy_results(report, "filesystem")
    {hex, git} = lock_inventory(lockfile)

    reported =
      case Enum.filter(results, &match?(%{"Target" => "mix.lock", "Type" => "hex"}, &1)) do
        [%{"Packages" => packages}] when is_list(packages) -> MapSet.new(packages, &identity/1)
        _ -> invalid!("dependencies.json: missing or ambiguous Hex inventory")
      end

    unless MapSet.subset?(hex, reported) and MapSet.subset?(reported, MapSet.union(hex, git)) do
      missing = hex |> MapSet.difference(reported) |> Enum.sort()
      unexpected = reported |> MapSet.difference(MapSet.union(hex, git)) |> Enum.sort()

      invalid!(
        "dependencies.json: Hex inventory mismatch; missing #{inspect(missing)}, unexpected #{inspect(unexpected)}"
      )
    end

    IO.puts("Hex packages checked: #{MapSet.size(hex)}")

    unless MapSet.size(git) == 0 do
      names =
        git |> Enum.sort() |> Enum.map_join(", ", fn {name, version} -> "#{name}@#{version}" end)

      IO.puts("Git dependencies not covered by the Hex advisory scan: #{names}")
    end

    trivy_findings(results, "dependencies", nil)
  end

  defp identity(%{"Name" => name, "Version" => version})
       when is_binary(name) and is_binary(version),
       do: {name, version}

  defp identity(_), do: invalid!("dependencies.json: invalid package identity")

  # Parse the lock as syntax; never evaluate it or intern atoms from it.
  defp lock_inventory(path) do
    case Code.string_to_quoted(File.read!(path),
           emit_warnings: false,
           static_atoms_encoder: fn name, _ -> {:ok, name} end
         ) do
      {:ok, {:%{}, _, entries}} ->
        {hex, git} =
          Enum.reduce(entries, {MapSet.new(), MapSet.new()}, fn
            {app, {:{}, _, ["hex", name, version | _]}}, {hex, git}
            when is_binary(app) and is_binary(name) and is_binary(version) ->
              {MapSet.put(hex, {name, version}), git}

            {app, {:{}, _, ["git", url, revision | _]}}, {hex, git}
            when is_binary(app) and is_binary(url) and is_binary(revision) ->
              {hex, MapSet.put(git, {app, revision})}

            _, _ ->
              invalid!("mix.lock: unsupported dependency entry")
          end)

        if MapSet.size(hex) == 0, do: invalid!("mix.lock: no Hex packages")
        {hex, git}

      _ ->
        invalid!("mix.lock: invalid lockfile")
    end
  end

  defp image_findings(report) do
    results = trivy_results(report, "container_image")

    unless Enum.any?(results, &match?(%{"Class" => "os-pkgs", "Packages" => [_ | _]}, &1)) do
      invalid!("image.json: Trivy did not inventory OS packages")
    end

    trivy_findings(results, "image", Map.get(report, "ArtifactName"))
  end

  defp trivy_results(%{"SchemaVersion" => 2, "ArtifactType" => type, "Results" => results}, type)
       when is_list(results),
       do: results

  defp trivy_results(_, type), do: invalid!("invalid Trivy #{type} report")

  defp trivy_findings(results, category, artifact) do
    Enum.flat_map(results, fn
      %{"Type" => type, "Target" => target} = result when is_binary(type) and is_binary(target) ->
        target = normalize_target(target, artifact)

        case Map.get(result, "Vulnerabilities", []) do
          entries when is_list(entries) ->
            Enum.map(entries, &trivy_finding(&1, category, type, target))

          _ ->
            invalid!("invalid Trivy vulnerability list")
        end

      _ ->
        invalid!("invalid Trivy result")
    end)
  end

  defp normalize_target(target, artifact) when is_binary(artifact) and artifact != "" do
    if String.starts_with?(target, artifact <> " ("),
      do: String.replace_prefix(target, artifact, "image"),
      else: target
  end

  defp normalize_target(target, _), do: target

  defp trivy_finding(
         %{
           "VulnerabilityID" => id,
           "PkgName" => package,
           "InstalledVersion" => version,
           "Severity" => severity
         } = item,
         category,
         type,
         target
       )
       when is_binary(id) and is_binary(package) and is_binary(version) and
              severity in @severities do
    target =
      case item["PkgPath"] do
        path when is_binary(path) and path != "" -> target <> " :: " <> path
        _ -> target
      end

    fix =
      case item["FixedVersion"] do
        version when is_binary(version) and version != "" -> version
        _ -> "not available in report"
      end

    {[category, id, type, target, package, version], severity,
     "#{package}@#{version} in #{target}", "fix: #{fix}"}
  end

  defp trivy_finding(_, _, _, _), do: invalid!("invalid Trivy finding")

  defp active_exceptions(entries) when is_list(entries) do
    today = Date.utc_today()

    entries
    |> Enum.reduce({MapSet.new(), %{}}, fn
      %{"key" => [category | _] = key, "reason" => reason, "expires" => date}, {seen, active}
      when is_list(key) and is_binary(reason) and is_binary(date) ->
        valid_shape? =
          (category == "source" and length(key) == 4) or
            (category in ~w(dependencies image) and length(key) == 6)

        with true <- valid_shape? and nonempty?(reason) and Enum.all?(key, &nonempty?/1),
             false <- MapSet.member?(seen, key),
             {:ok, expiry} <- Date.from_iso8601(date),
             true <- Date.to_iso8601(expiry) == date do
          active =
            if Date.after?(expiry, today) do
              Map.put(active, key, {reason, expiry})
            else
              IO.puts(:stderr, "Expired exception: #{inspect(key)} (#{expiry})")
              active
            end

          {MapSet.put(seen, key), active}
        else
          _ -> invalid!("invalid or duplicate security exception")
        end

      _, _ ->
        invalid!("invalid security exception")
    end)
    |> elem(1)
  end

  defp active_exceptions(_), do: invalid!("exceptions must be a JSON list")

  defp nonempty?(value), do: is_binary(value) and String.trim(value) != ""
  defp invalid!(message), do: raise(ArgumentError, message)
end
