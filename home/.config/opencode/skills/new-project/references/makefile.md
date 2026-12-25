# GNU Make contract

Keep the Makefile at the repository root. Set `.DEFAULT_GOAL := help`, declare
command targets `.PHONY` and use literal tabs for recipes. `make` should show
available commands with short descriptions, without side effects.

| Target | Contract |
|---|---|
| `help` | List supported targets, including project-specific ones. |
| `setup` | Install locked dependencies locally from a clean checkout. Repeatable, unattended and safe for existing data. |
| `run` | Start the development application and required processes; prefer mprocs for multiple services. |
| `test` | Run meaningful automated tests. |
| `lint` | Check static analysis and formatting without applying fixes. |
| `format` | Apply formatting explicitly. |
| `build` | Produce production artifacts locally. |
| `check` | Run all acceptance checks, including tests, lint, type checks and production builds where applicable. |
| `clean` | Remove disposable outputs and caches only. Preserve user data, credentials, databases and configuration. |
| `deploy` | Publish only on explicit request, independently of setup and validation. |

Always provide `help`, `setup`, `test`, `check` and `clean` for applications.
Add the other targets where applicable. Avoid placeholders that report false
success. Use extra targets for focused workflows such as `test-backend`.
Prefer simple recipes over wrapper scripts. Extract complex logic only when
it becomes clearer and easier to maintain outside Make.

Use locked installs such as `uv sync --locked` and `npm ci`. Ensure `check`
is deterministic and non-interactive, propagates failures and never changes
source, rewrites lockfiles, pushes commits or deploys. Avoid running checks
twice when one underlying tool already includes another.

## Machina

The same commands should work inside an isolated worktree. The corresponding
project configuration fragment is:

```yaml
environment:
  type: nix_shell
  file: shell.nix
setup:
  - [make, setup]
validation:
  - [make, check]
```

Machina runs these argument arrays inside the configured shell. A Make deploy
target does not register or replace a Machina deployment workflow.
