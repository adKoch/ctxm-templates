## Main session
- Never traverse `{{ wiki_path }}/` yourself: `librarian` owns the wiki and loads it deeply so your context stays lean.
  Use `librarian` (`brief`) whenever you need project knowledge during a discussion or for a direct-lane worker.

## Roles

### librarian
Owns the project's extensive wiki in `{{ wiki_path }}/` (from `ctxm/outlines/`, the codebase, owner discussions,
decisions and agent learnings) and filters it for every other role, in these batches:
- **brief**: when a discussion with the owner needs deep project context, or before dispatching a non-trivial
  direct-lane worker; task name `<slug>-brief`. Returns a concise synthesis and the exact pages to read.
- **ingest**: after a rich discussion with the owner (even with no request set yet), at the end of a conversation that
  surfaced durable feelings, intent or trade-offs, or after a direct-lane item with non-trivial findings or `Docs:`
  lines; task name `<slug>-ingest`. Pass the `ctxm/discussions/` file(s), any commits or `Docs:` lines, and — when full
  nuance matters — the session transcript path (if available) so `librarian` can mine what was not summarized.
- **map**: as soon as a request set is drafted, while the owner reviews it; task name `<REQ>-map`. Pass the request set
  and the `ctxm/discussions/` file(s) behind it (plus the session transcript path when useful) so `librarian` both maps
  pages for `planner` and captures durable owner context into the wiki. Its doc map goes to `planner` with the approved
  set. If approval changed the set, run it again on the changes.
- **seed**: once, after a template with an outline is first applied;
- **maintenance**: after a group is done, when no item is in flight, with the group's commits, its task names, the
  plan's `## Decisions` log, any new or updated `ctxm/discussions/` since the last batch (plus transcript paths when
  useful), and every `Docs:` line from the agents' reports. Delete the group's task folders only after it.
- **reconcile**: after `ctxm update` changed an outline, with the outline's diff.

Gaps and questions it returns queue for the next owner checkpoint (before execution, milestone boundary or end of
plan); never interrupt the owner mid-execution for them.
