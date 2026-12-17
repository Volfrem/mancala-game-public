# Mancala Game

A locally hosted Kalah game built with Elixir, Phoenix, and LiveView. Two players can share a browser, or one player can play against the computer. Start a game to view the board: six pits per player, four seeds per pit, and two empty stores. Player 1 starts.

Choose **Start a new game** for two people or **Play against the computer** for solo play. In solo play, you go first and the computer plays the upper row. **Play again** keeps the selected mode.

Open **How to play** on the opening screen or above the board to read the rules without leaving the game.

Round pits sit in two facing rows, with longer wells for the stores. Pits you can play have a heavier rim. Wells with more than six seeds show an overlapping heap rather than individual seeds. The gold numbers always show the exact counts.

On your turn, choose a nonempty pit on your side. Its seeds are sown counterclockwise, including your store but skipping the other player's. If the last seed lands in your store, you take another turn; otherwise, play passes to the other player.

The board shows the path of a move, including any capture or final sweep. Wait for the motion to finish before choosing the next pit. With reduced motion enabled in your browser or system, the board updates without animation. Open **Last move** to read the ordered destinations and transfers.

If the last seed lands in an empty pit on your side and the pit directly across from it contains seeds, move the landing seed and all the opposite seeds to your store.

After sowing and any capture, the game ends if either player's pits are all empty, even if the move would otherwise grant an extra turn. Any remaining seeds go to the store on their own side. The higher score wins; equal scores are a draw. No further moves are allowed on that board. Choose **Play again** to start a fresh game with Player 1 to move.

## Run from the terminal

Requires Elixir 1.18 and Erlang/OTP 27.

```sh
mix local.hex --force
mix local.rebar --force
mix setup
mix phx.server
```

Open http://localhost:4000. Stop the server with Ctrl+C twice.

## Run with Docker

Requires Docker with Compose.

```sh
docker compose up --build
```

Open http://localhost:4000. Stop with Ctrl+C, then run `docker compose down` to remove the container. The published port is bound to the local machine.

Compose builds the development image, which also runs Storybook. To try the smaller runtime release separately, use Docker and OpenSSL:

```sh
docker build --pull -t mancala-runtime .
SECRET_KEY_BASE="$(openssl rand -hex 64)" docker run --rm \
  -e SECRET_KEY_BASE -e PHX_HOST=localhost -p 127.0.0.1:4100:4000 mancala-runtime
```

Open http://localhost:4100 for the game. The runtime image runs as a non-root user and does not include Storybook, Mix, or the build toolchain.

## Tests and formatting

```sh
mix test
mix format --check-formatted
mix compile --warnings-as-errors
```

Or using Docker:

```sh
docker compose run --rm web mix test
docker compose run --rm web mix format --check-formatted
```

Unit tests cover the initial state, multi-lap sowing, extra turns, captures, and end-of-game scoring. LiveView acceptance tests cover starting a game, passing turns, consecutive extra turns, captures, finished games, and invalid selections.

### Browser regression tests

With Node.js 22, npm, and the project's Mix dependencies installed, run:

```sh
npm --prefix test/browser ci
(cd test/browser && npx --no-install playwright install chromium)
npm --prefix test/browser test
```

Leave ports 4000 and 4001 free so Playwright can start and stop its own Phoenix server. To test an already-running preview built from this checkout, including a Docker Compose preview, use `MANCALA_USE_RUNNING_SERVER=1 npm --prefix test/browser test` instead. On Linux, use `playwright install --with-deps chromium` if browser system dependencies are missing.

The Chromium suite covers landing-time counts, input during extra-turn playback, reduced motion, and keyboard restart behavior. Pull requests run the suite automatically and retain failure traces in the `browser-test-results` artifact.

## Vulnerability scanning

With Elixir/Mix, Docker, and Trivy 0.76.2 on your `PATH`, run:

```sh
mix local.hex --force
mix local.rebar --force
mix deps.get
mix escript.install hex sobelow 0.16.0 --force
mix compile --warnings-as-errors
PATH="${MIX_HOME:-$HOME/.mix}/escripts:$PATH" mix security.scan
```

Sobelow checks the Elixir/Phoenix source; Trivy checks Hex packages from `mix.lock` and scans a freshly built runtime release image. The separate Compose development image is not part of this scan. A missing or mismatched Hex package inventory fails as incomplete. The report lists each Git-sourced dependency not covered by the Hex advisory scan. The scanners need network access for current advisory data and the image build. Pull requests run the same check and retain the reports as the `security-reports` artifact, including when findings block the check.

Exit codes: `0` means all scans completed with no blocking findings; `1` means high or critical findings need triage; `2` means a scan or its policy could not be evaluated. Sobelow's SARIF `error` level is treated as high. Findings are not automatically waived. To record a reviewed exception in `security/exceptions.json`, copy the exact printed `Triage key` into `key` and add a nonempty `reason` and an `expires` date (`YYYY-MM-DD`). The exception stops applying at the start of that date in UTC. The finding remains in the report while the exception is active.

`mix security.scan` writes reports to `tmp/security-reports` by default; pass a directory to change this. To recheck reports without rerunning the scanners, run `mix security.check tmp/security-reports`. Run `mix test test/mancala/security_check_test.exs test/mancala/security_scan_test.exs` to test the policy and scanner error handling.

## Component development

Open [Phoenix Storybook](http://localhost:4001) while the server is running, including when using Docker. Stories in `storybook/` preview the welcome screen and the board at the start, after a turn passes, after an extra turn or capture, and at the end of the game. Storybook runs on a separate endpoint in development and test environments; the game endpoint does not expose it.

Styles use Tailwind CSS 4 and daisyUI 5. Run `mix assets.build` for a fresh CSS build; the development server rebuilds CSS as styles and component classes change. Phoenix reloads application code during development. daisyUI styles the start button; board geometry uses application styles. daisyUI and Heroicons are pinned dependencies managed by Mix.

The application needs no database or Node.js installation. Game state belongs to the current browser connection; reloading the page returns to the opening screen.
