## Roles

### librarian
Additional `agents-base` batches and checkpoints:
- **map**: as soon as a request set is drafted, while the owner reviews it; task name `<REQ>-map`. Pass the request set
  and the `ctxm/discussions/` file(s) behind it (plus the session transcript path when useful) so `librarian` both maps
  pages for `planner` and captures durable owner context into the wiki. Its doc map goes to `planner` with the approved
  set. If approval changed the set, run it again on the changes.
- **maintenance (plan groups)**: after a group is done, when no item is in flight, pass the group's commits, its task
  names, the plan's `## Decisions` log, any new or updated `ctxm/discussions/` since the last batch (plus transcript
  paths when useful), and every `Docs:` line from the agents' reports. Delete the group's task folders only after it.
- Gaps and questions `librarian` returns queue for the next owner checkpoint (before execution, milestone boundary or
  end of plan); never interrupt the owner mid-execution for them.
