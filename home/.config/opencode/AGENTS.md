# Personal development conventions

These are defaults. Follow more specific repository instructions and established conventions.

## Collaboration

- Be concise and direct. Challenge assumptions when warranted, explain meaningful
  trade-offs and recommend an approach. Ask when requirements are genuinely ambiguous.
- Respect agreed decisions, scope and unrelated working tree changes.
- Every dependency, abstraction, test and document has a maintenance cost.
  Avoid speculative features and unnecessary compatibility layers.

## Engineering

- Prefer pragmatic functional programming: pure, deterministic domain logic with
  I/O, time and other side effects at the boundaries. Separate decisions from execution.
- Favor immutable values, explicit dependencies and composition over inheritance.
  Avoid mutating inputs or shared state. Keep necessary mutation local.
- Compose small functions. Use pipelines, higher-order functions and pattern
  matching when they improve clarity. Prefer readability over cleverness.
- Model domain concepts with explicit types. Make invalid states hard to represent.
  Prefer explicit error values for expected failures.
- Use descriptive names and self-documenting code. Do not add code comments.
- Separate domain logic, persistence, integrations and presentation. Prefer
  local-first solutions with minimal infrastructure.
- Maintain one authoritative source of data. Change generators or inputs rather
  than generated output. Preserve data through reproducible migrations.
- Protect secrets, private data and local configuration. Explicitly select public fields.

## Environment and tools

- This machine runs NixOS. Use `nix develop` or `nix develop --command ...`
  for project work; use `nix-shell` for shell.nix-only projects.
- Declare tools in Nix. Install application dependencies locally, commit lockfiles
  with dependency changes and avoid host modifications.
- Prefer existing Make targets: `make help`, `setup`, `run`, `test`, `lint`,
  `format`, `build`, `check`, `clean`, `deploy`. Run `make check` for acceptance.
  Deploy only on explicit request.
- Python: uv, project-local virtual environments, type hints, frozen dataclasses,
  Ruff, pytest, argparse for CLIs, Textual for TUIs and FastAPI for backends.
- Web: strict TypeScript, Vite and Bootstrap. Choose frameworks and static site
  generators per project. Prefer SQLite, Alembic and mprocs where applicable.
- Build responsive, semantic interfaces with keyboard access and visible focus.
  Use Firefox MCP to reproduce problems and verify rendered changes and user flows.
  Prefer Playwright with Firefox for browser tests.

## Validation and documentation

- Test meaningful behavior, failure cases and realistic regressions. Avoid trivial,
  redundant, implementation-coupled or excessively mocked tests and coverage quotas.
- Keep tests deterministic and independent of credentials, live services and
  production data. Iterate with focused checks, then run applicable acceptance
  checks according to repository validation ownership. Never weaken validation.
  Report failures and checks that couldn't run.
- Keep setup, usage, validation and deployment instructions current in README.md.
  Prefer updating existing docs. Create dedicated documents only when needed.
  Avoid unsolicited plans, summaries and progress files.

## Git and workflows

- Default to `main`, `feat/`, `fix/` and `refactor/` branches, atomic changes and
  Conventional Commits. Commit or push only when requested. Never rewrite shared
  history; leave feature branch rewrites to me.
- Load `new-project` when scaffolding a project. Keep setup and validation
  unattended and compatible with isolated Git worktrees.
- Load `machina` for Machina task management and plan submission. Create tasks
  only when requested. Preserve decisions, dependencies and acceptance criteria.
