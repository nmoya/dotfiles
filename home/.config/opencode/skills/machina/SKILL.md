---
name: machina
description: Use for Machina task CRUD, dependency and blocker queries, archiving tasks, or turning an agreed implementation plan into queued Machina tasks.
---

# Machina

Machina is my local engineering orchestrator. Read `references/api.md` before
using its HTTP API. Never edit its SQLite database directly.

## Resolve the target

1. List projects. Use an explicitly named project or match the resolved Git
   checkout root against the configured paths. For a linked worktree, use
   `git worktree list --porcelain` to identify the main checkout.
2. Ask if there is no unambiguous match. Don't infer an ID from a directory name.
   Check that the project is enabled before writing.
3. Resolve human task numbers within that project. Verify the task's project
   before updating it. "Delete" means archive, which is terminal.

## Publish a plan

Discussing a plan or drafting tasks does not authorize submission. Creating
tasks queues executable work that can start immediately. Submit only when
requested, including via `/machina-plan`.

1. Extract the agreed outcome, constraints and acceptance criteria. Leave out
   rejected alternatives. Resolve material open questions before writing.
2. Check existing project tasks for overlap. Reuse existing work where possible;
   report overlaps and don't silently duplicate or modify existing tasks.
3. Split by independently verifiable outcomes. Keep tightly coupled changes
   together. Each description should start with a short action-oriented summary
   and include context, scope, decisions, acceptance criteria and relevant
   validation. The executing agent cannot see this conversation.
4. Express real prerequisites with plan keys. Keep independent work independent.
   Submit the whole plan atomically, not as sequential creates. If existing
   prerequisites cannot be represented, resolve that before queuing work.
5. Report the project, task numbers, summaries and dependencies. Distinguish
   new work from reconciled duplicates and skipped items. Queued is not completed.
