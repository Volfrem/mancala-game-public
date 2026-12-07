# Mancala Game

A locally hosted Kalah game built with Elixir, Phoenix, and LiveView. Two players share a browser. Start a game to view the board: six pits per player, four seeds per pit, and two empty stores. Player 1 starts.

On your turn, choose a nonempty pit on your side. Its seeds are sown counterclockwise, including your store but skipping the other player's. If the last seed lands in your store, you take another turn; otherwise, play passes to the other player.

If the last seed lands in an empty pit on your side and the pit directly across from it contains seeds, move the landing seed and all the opposite seeds to your store. End-of-game scoring is not part of this version.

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

Unit tests cover the initial state, multi-lap sowing, extra turns, and when captures do or do not occur. LiveView acceptance tests cover starting a game, passing turns, consecutive extra turns, capture results, and invalid selections.

## Component development

Open [Phoenix Storybook](http://localhost:4001) while the server is running, including when using Docker. Stories in `storybook/` preview the welcome screen and the board at the start, after a turn passes, after an extra turn is earned, and after a capture. Storybook runs on a separate endpoint in development and test environments; the game endpoint does not expose it.

Styles use Tailwind CSS 4 and daisyUI 5. Run `mix assets.build` for a fresh CSS build; the development server rebuilds CSS as styles and component classes change. Phoenix reloads application code during development. daisyUI styles the start button; board geometry uses application styles. daisyUI and Heroicons are pinned dependencies managed by Mix.

The application needs no database or Node.js installation. Game state belongs to the current browser connection; reloading the page returns to the opening screen.
