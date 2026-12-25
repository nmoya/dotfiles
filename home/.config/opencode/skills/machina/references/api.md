# Machina task API

Default base: `http://127.0.0.1:8000`. Use an HTTP client with JSON bodies.
See `/docs` or `/openapi.json` on that instance for the running contract.
If unreachable, report the failure rather than starting another scheduler.

## Identify and read

| Request | Result |
|---|---|
| `GET /api/projects` | Array of projects including `id`, `path`, `enabled` |
| `GET /api/tasks?project_id={project_id}` | Object with `tasks`; optionally add `&status=open`, `completed` or `archived` |
| `GET /api/tasks/{id}` | Task including `updated_at`, `notes`, `depends_on_task_ids` and unsatisfied `blocked_by` |
| `GET /api/tasks/{id}/prerequisites` | Direct prerequisites |
| `GET /api/tasks/{id}/dependents` | Direct dependents |

`#42` is `number: 42` within a project. Use the matching task's `id` in URLs.

## Create and queue

`POST /api/tasks` creates a single task. Example JSON:

```json
{
  "project_id": "example",
  "description": "Handle empty search results\nShow an empty state and verify it with a query matching no records.",
  "idempotency_key": "example-empty-search-v1"
}
```

`POST /api/tasks/plan` creates all tasks and dependency edges in one transaction:

```json
{
  "project_id": "example",
  "idempotency_key": "example-search-plan-v1",
  "tasks": [
    {
      "key": "api",
      "description": "Add a search endpoint\nReturn matching records and test empty and non-empty responses."
    },
    {
      "key": "ui",
      "description": "Connect the search form to the endpoint\nVerify results, empty state and error recovery in Firefox.",
      "depends_on": ["api"]
    }
  ]
}
```

- Replace example values. Use `description` alone, not legacy `title`/`body`.
- Use a unique `idempotency_key` per intended submission (1–120 characters).
  Retry uncertain creates with the identical payload and key. HTTP 201 with
  `duplicate: true` identifies an existing submission. Investigate 409 conflicts
  before retrying; never bypass a conflict by changing keys blindly.
- Plans accept 1–100 tasks with unique `key` values (1–120 characters).
  `depends_on` references only keys in this plan, never existing task IDs.
  No cycles, self-dependencies or repeated prerequisites. Queue order is not a dependency.
- Plan responses include `plan_id`, `tasks`, `key_map` and `edges`. Match keys
  to task IDs using `key_map`. Tasks can be admitted immediately after creation.

## Edit and archive

Fetch the current task first. `PATCH /api/tasks/{id}` with the changed text
and exact `updated_at` from that read:

```json
{
  "description": "Updated task description and acceptance criteria",
  "base_updated_at": "<current updated_at>"
}
```

On `409 stale_edit`, refetch and reconcile concurrent changes before retrying.
`POST /api/tasks/{id}/archive` takes no body, preserves history and is terminal.
There is no hard delete. `/complete` and `/reopen` are separate POST actions
for open and completed tasks respectively.

## Change prerequisites

Only waiting, open tasks can change prerequisites. Use same-project task IDs.

- Add: `POST /api/tasks/{id}/dependencies` with `{"depends_on_task_id":"<id>"}`.
- Replace all: `PUT /api/tasks/{id}/dependencies` with `{"depends_on_task_ids":["<id>"]}`.
  An empty list clears all prerequisites.
- Remove one edge: `DELETE /api/tasks/{id}/dependencies/{depends_on_task_id}`.
