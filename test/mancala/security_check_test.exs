defmodule Mix.Tasks.Security.CheckTest do
  use ExUnit.Case
  import ExUnit.CaptureIO

  setup do
    directory =
      Path.join(System.tmp_dir!(), "mancala-policy-#{System.unique_integer([:positive])}")

    File.mkdir_p!(directory)
    on_exit(fn -> File.rm_rf!(directory) end)

    File.write!(Path.join(directory, "mix.lock"), """
    %{
      "fixture": {:hex, :fixture, "1.0", "checksum"},
      "another": {:hex, :another, "2.0", "checksum"},
      "asset": {:git, "https://example.invalid/asset", "abc123", []},
    }
    """)

    source = %{
      version: "2.1.0",
      runs: [
        %{
          tool: %{driver: %{name: "Sobelow"}},
          invocations: [%{executionSuccessful: true}],
          results: []
        }
      ]
    }

    dependencies = %{
      "Type" => "hex",
      "Target" => "mix.lock",
      "Packages" => [
        %{"Name" => "fixture", "Version" => "1.0"},
        %{"Name" => "another", "Version" => "2.0"}
      ]
    }

    image = %{
      "Class" => "os-pkgs",
      "Type" => "debian",
      "Target" => "scan:random (debian)",
      "Packages" => [%{"Name" => "fixture", "Version" => "1.0"}]
    }

    write(directory, "source.sarif", source)
    write(directory, "dependencies.json", trivy("filesystem", [dependencies]))
    write(directory, "image.json", trivy("container_image", [image]))
    write(directory, "exceptions.json", [])
    %{directory: directory, dependencies: dependencies, image: image, source: source}
  end

  test "complete clean reports pass and identify dependencies outside Hex coverage", %{
    directory: dir
  } do
    output = capture_io(fn -> assert check(dir) == 0 end)
    assert output =~ "Hex packages checked: 2"
    assert output =~ "asset@abc123"
    assert output =~ "0 blocking"
  end

  test "partial and mismatched Hex inventories fail as incomplete", %{
    directory: dir,
    dependencies: deps
  } do
    for packages <- [
          Enum.take(deps["Packages"], 1),
          [%{"Name" => "fixture", "Version" => "1.1"} | tl(deps["Packages"])]
        ] do
      write(dir, "dependencies.json", trivy("filesystem", [%{deps | "Packages" => packages}]))

      assert capture_io(:stderr, fn ->
               refute capture_io(fn -> assert check(dir) == 2 end) =~ "Totals:"
             end) =~ "Hex inventory mismatch"
    end
  end

  test "missing, malformed and unsuccessful reports are not clean", %{
    directory: dir,
    source: source
  } do
    File.rm!(Path.join(dir, "image.json"))
    assert capture_io(:stderr, fn -> assert check(dir) == 2 end) =~ "image.json"
    File.write!(Path.join(dir, "image.json"), "not JSON")
    assert capture_io(:stderr, fn -> assert check(dir) == 2 end) =~ "image.json"
    [run] = source.runs

    write(dir, "source.sarif", %{
      source
      | runs: [%{run | invocations: [%{executionSuccessful: false}]}]
    })

    assert capture_io(:stderr, fn -> assert check(dir) == 2 end) =~ "source.sarif"
  end

  test "a Sobelow error blocks and shows its source location", %{directory: dir, source: source} do
    finding = %{
      ruleId: "SBLW003",
      level: "error",
      message: %{text: "Check content policy"},
      partialFingerprints: %{primaryLocationLineHash: "fixture-hash"},
      locations: [
        %{
          physicalLocation: %{artifactLocation: %{uri: "lib/router.ex"}, region: %{startLine: 10}}
        }
      ]
    }

    [run] = source.runs
    write(dir, "source.sarif", %{source | runs: [%{run | results: [finding]}]})

    output = capture_io(fn -> assert check(dir) == 1 end)
    assert output =~ "[HIGH]"
    assert output =~ "lib/router.ex:10"
    assert output =~ "Check content policy"
  end

  test "high and critical findings block and show the fix", %{directory: dir, image: image} do
    for severity <- ["HIGH", "CRITICAL"] do
      write(
        dir,
        "image.json",
        trivy("container_image", [Map.put(image, "Vulnerabilities", [finding(severity)])])
      )

      output = capture_io(fn -> assert check(dir) == 1 end)
      assert output =~ "[#{severity}]"
      assert output =~ "TEST-001"
      assert output =~ "fixture@1.0"
      assert output =~ "fix: 1.1"
    end
  end

  test "exceptions expire and apply only to the same target", %{directory: dir, image: image} do
    image = Map.put(image, "Vulnerabilities", [finding("HIGH")])

    exception = %{
      key: ["image", "TEST-001", "debian", "image (debian)", "fixture", "1.0"],
      reason: "Fixture reviewed",
      expires: "2099-01-01"
    }

    write(dir, "exceptions.json", [exception])
    write(dir, "image.json", trivy("container_image", [image]))
    assert capture_io(fn -> assert check(dir) == 0 end) =~ "Fixture reviewed"

    write(
      dir,
      "image.json",
      trivy("container_image", [image, %{image | "Target" => "other/location"}])
    )

    assert capture_io(fn -> assert check(dir) == 1 end) =~ "1 blocking, 1 excepted"

    write(dir, "image.json", trivy("container_image", [image]))
    write(dir, "exceptions.json", [%{exception | expires: Date.to_iso8601(Date.utc_today())}])
    assert capture_io(:stderr, fn -> assert check(dir) == 1 end) =~ "Expired exception"
  end

  defp check(dir) do
    apply(Mix.Tasks.Security.Check, :evaluate, [
      dir,
      Path.join(dir, "mix.lock"),
      Path.join(dir, "exceptions.json")
    ])
  end

  defp write(dir, filename, data), do: File.write!(Path.join(dir, filename), JSON.encode!(data))

  defp trivy(type, results),
    do: %{SchemaVersion: 2, ArtifactType: type, ArtifactName: "scan:random", Results: results}

  defp finding(severity) do
    %{
      "VulnerabilityID" => "TEST-001",
      "PkgName" => "fixture",
      "InstalledVersion" => "1.0",
      "Severity" => severity,
      "FixedVersion" => "1.1"
    }
  end
end
