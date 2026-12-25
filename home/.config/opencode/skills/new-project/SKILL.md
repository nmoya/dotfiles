---
name: new-project
description: Use when creating, scaffolding or bootstrapping a new project from scratch, or standardizing an existing project's Nix and Make development interface.
---

# New projects

Establish the intended users, behavior, runtime and deployment constraints.
Use the simplest design that meets them. Treat global technology preferences
as defaults, not a dependency checklist. Choose the frontend per project;
consider whether a static site generator is needed at all.

1. Inspect the destination. Preserve existing work and follow language-native
   layouts. Create `src/` and `tests/` as needed, without empty placeholders,
   speculative layers, `docs/` or `scripts/` by default.
2. Follow `references/nix.md` for a pinned, project-specific development shell.
   Keep application packages local and include dependency manifests and locks.
3. Follow `references/makefile.md` for the common developer and Machina commands.
4. Add a suitable `.gitignore`. Document setup, usage, validation and applicable
   deployment in README.md. Provide a concise project AGENTS.md covering only
   local architecture, constraints, commands and validation ownership.
5. Verify the documented workflow from a clean checkout or isolated copy. Run
   setup twice to check repeatability, run acceptance checks, smoke-test the
   application where applicable, and verify `nix-shell` compatibility. Report
   anything unverified. Do not deploy or register projects with Machina as
   part of scaffolding.
