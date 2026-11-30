## Work records (itil)
How the agents' work maps onto records. Main creates every record and makes every move; the other roles only read.
- **Request set:** a `service_request`, created when the owner approves the set; its folder is
  `ctxm/requests/<REQ key>-<slug>/` and its `request.md` opens with the key. `in_progress` when the first item starts
  (direct work: when the worker starts), `fulfilled` when its last item merges, `closed` once the owner has seen the
  summary. A dropped set is `cancelled`.
- **Plan item and direct work:** a `task` per work item, created when the plan is saved (direct work: when the owner
  approves it), linked `relates_to` its request and `depends_on` each `after:` item. Title: the task name; assignee:
  the role; tags `foundation` or `standard`, `inspect-item` on an item inspected alone, `direct` or `smallfix` on
  direct work. Write each item's key into the plan beside its id. `in_progress` when its worker starts, `done` when it
  merges, `cancelled` when a replan drops it. A replan creates tasks only for added items.
- **Rounds:** tag `round-1`, `round-2`, `round-3` on the task, one at a time; the third round's limit is still the
  owner's.
- **Defects:** a defect, a regression on `main` or a failure whose cause is unknown is a `problem`, linked `affects`
  the task or request it was found in. Its fix item is a `task` linked `resolves` the problem; the problem moves to
  `resolved` when the fix merges, and `closed` once a later check passed on it.
- **Group inspection:** its fix item is a `task` tagged `group-fix`, linked `relates_to` each item the inspector read.
- **Waiting on the owner:** tag `owner` on the record that waits, untagged when they answer; the question itself
  stays in the discussion or progress notes.
- **With releases** (release-planning): one `release` record per version, titled `v<x.y.z>`, created with the
  release plan; every request set assigned to it is linked `relates_to` it. `built` when the release scope is merged,
  `tested` when the final test passes, `deployed` when the owner approves and `v<x.y.z>` is tagged, `closed` once the
  changelog is out. Each RC record (`ctxm/releases/`) names the release key. Small items merged since the last release
  are the `direct` and `smallfix` tasks done since then; link each `relates_to` the release it ships in. Milestone and
  final tests are not records: their defects are problems.
- Proposals stay Markdown files in `ctxm/proposals/`; a proposal placed in a request or sweep item names its key.
- Agents are given the key of their record with their task name; they read it, never move it.

## Resume point
- With itil, `itil status` comes first at every session start (the hook prints it). The records hold what is in
  flight, who has it, rounds and what waits on the owner; `ctxm/main/progress.md` keeps only what records cannot: the
  last decisions with their reasons, what the owner was asked and the next step, naming records by key.
