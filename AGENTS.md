# Project instructions

## Product and implementation

- Use reusable Phoenix function components with Phoenix Storybook stories. Use daisyUI for applicable UI controls and keep application-specific board styling scoped under `.mancala-ui`.
- Build a locally runnable Kalah game using Elixir, Phoenix, and LiveView.
- Use six pits per player and four starting seeds per pit. Specify remaining game rules explicitly in the relevant future tasks before implementing them.
- Support local execution from the terminal and through Docker.
- Maintain professional documentation explaining what the game does, prerequisites, local startup, Docker startup, and how to run tests. Document working commands as implementation is added.
- Keep documentation focused on current product behavior, setup, usage, and contribution guidance. Use `tasks/` for actionable work descriptions.

## Work and review

- Planned work lives in `tasks/`. Tasks describe business behavior, scope, dependencies, and acceptance criteria without technical implementation requirements.
- Implement only the agreed task scope, in small business increments that a person can review.
- Use a separate branch and PR for each task. Stacked PRs may be used when dependencies justify them.
- Prepare changes for user review. Commit and push only after explicit user approval; publishing a PR must respect this requirement.
- Write commit messages that explain meaningful changes and reflect the project's evolution.
- Keep the repository private unless the user explicitly requests otherwise.

## Verification

- Test implementation using automated tests following the testing pyramid.
- Include acceptance tests for business flows and the task's observable outcomes.
- Run checks appropriate to each change and report results and any limitations.

## Project scaffolding

- Start projects with the official language or framework generator when available (for example, `mix phx.new` for Phoenix). Adapt the generated scaffold to the product instead of assembling framework infrastructure manually.
