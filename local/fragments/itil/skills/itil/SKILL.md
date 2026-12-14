---
name: itil
description: How to use the itil CLI in this project - the dashboard, creating, reading, updating and moving work records (requests, tasks, problems, changes, releases), links between them, saved views, and reserving shared resources (a test database, a port, a device) so two agents never use one at once. Use whenever work starts, changes state or finishes, when a record key (TSK-12, REQ-3, PRB-1) is mentioned, or before using a shared resource.
---
# Using itil

`itil` is a local ITSM tool: records of typed kinds in one SQLite file, with a workflow per type, links, saved views
and a dashboard. In this project the database is `{{ project.path }}/{{ itil_db }}`, in the main checkout:
`{{ agent_dir }}/settings.json` sets `ITIL_DB` to it for sessions that load it, a worktree's too, so run `itil …` as it
is. Outside such a session (or in an agent that does not read `{{ agent_dir }}/settings.json`), pass
`--db {{ project.path }}/{{ itil_db }}`. Add `--json` whenever an agent or script reads the output: one JSON object on
stdout, errors as one JSON object on stderr.

## Setup (once)
- `itil` is installed once per user and runs from the host, not from the project's dev shell. Check: `itil --version`.
- A new project: `itil db init` creates the database with the ITIL pack (types, views, dashboard). Each person once:
  `itil db set me <user>`, so `mine` and reservations know who "me" is.

## Exit codes
`0` done · `1` refused (unknown record, a rule broken, a bad value — nothing was saved) · `2` usage error (the command
line is wrong) · `3` conflict (a shared resource is held by someone else in that window). Read the message: it lists
every problem.

## Reading
- `itil status`: the dashboard, every view with its records now (mine, urgent, in flight, overdue, stale, reserved…).
  Start a session with it.
- `itil record show TSK-12`, `itil record history TSK-12` (every change, oldest first), `itil record related TSK-12`.
- `itil record list [--type task] [--state open] [--view mine] [--where 'priority<=2'] [--due-before +1d]`.
- `itil link list TSK-12`: its outgoing and incoming links.
- `itil view list`, `itil type show task` (fields, states and allowed moves), `itil type describe task` (JSON Schema).

## Writing
- Create: `itil record create task --title "Parse typed times" --description "Plan: ctxm/plans/… item 3"
  [--assignee alice] [--due tomorrow] [--set priority=2] [--tag parser]`. It prints the new key (`TSK-12`); with
  `--json`, `{"id", "key", "record"}`.
- Change: `itil record set TSK-12 [--title …] [--set name=value]… [--clear name]… [--tag x] [--untag x]
  [--assignee u]`: all changes saved together or none.
- Move: `itil record move TSK-12 in_progress`. Only the moves the type allows (`itil type show <type>`); a refused
  move names the allowed ones. Usual paths:
  - `task`: open → in_progress → done (or cancelled).
  - `service_request`: new → in_progress → fulfilled → closed.
  - `problem`: new → assess → root_cause → fix_in_progress → resolved → closed.
  - `change`: new → assess → authorize → scheduled → implement → review → closed.
  - `release`: planned → built → tested → deployed → closed.
- Link: `itil link add TSK-12 depends_on TSK-9`. Kinds: `caused_by`, `resolves`, `depends_on`, `affects`,
  `duplicates`, `relates_to`. A fix links `resolves` to its problem; a task `relates_to` its request.
- Times can be typed as `now`, `+2h`, `-30m`, `+1d`, `today 14:00`, `tomorrow`, `30.11.2026 14:30` or ISO 8601, read
  in local time and stored as UTC. Printed times are local (`30.11.2026 14:30`); `--utc` prints UTC; `--json` gives
  RFC 3339 UTC.

## Shared resources
A resource is a record (`itil record create resource --title "test-db" --set kind=database`); a reservation holds it
for a window, and two open reservations of one resource never overlap.
- `itil reserve RES-1 --for 2h --purpose "TSK-12 load test"` (or `--until 18:00`) prints the reservation key
  (`RSV-4`). Exit code 3: taken; the message names the holder and the window. Do not use the resource then.
- `itil extend RSV-4 --for 1h` moves the end; `itil release RSV-4` ends it now. Release as soon as you are done; a
  reservation nobody released stays visible in `itil status` until its end.

## Never
- Edit, copy over or delete the database file, or run SQL on it.
- Set `ITIL_NOW` (it fixes "now" for tests only).
- Use a shared resource without a reservation, or after `reserve` exited with 3.
