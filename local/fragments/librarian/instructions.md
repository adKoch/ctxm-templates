## Main session
- Never traverse `{{ wiki_path }}/` yourself: `librarian` owns the wiki and loads it deeply so your context stays lean.
  Use `librarian` (`brief`) whenever you need deep project knowledge during a discussion or before delegating work.

## Roles

### librarian
Owns the project's extensive wiki in `{{ wiki_path }}/` (from `ctxm/outlines/`, project files, owner discussions,
decisions and learnings) and filters it for main and other roles.{% if tool_format == "antigravity" %} Pass `Model: "{{ model_standard }}"` explicitly when invoking `librarian` via `invoke_subagent`.{% endif %} Dispatch in these batches:
- **brief**: when a discussion with the owner needs deep project context, or before starting/delegating non-trivial
  work; task name `<slug>-brief`. Returns a concise synthesis and the exact pages to read.
- **ingest**: after a rich discussion with the owner, a new decision, or a finished piece/round with durable lessons;
  task name `<slug>-ingest`. Pass the discussion/decision file(s), any commits or `Docs:` lines, and — when full
  nuance matters — the session transcript path (if available) so `librarian` can mine what was not summarized.
- **seed**: once, after `librarian` or a template with an outline is first applied;
- **maintenance**: periodically or after a milestone/batch, to check wiki pages against recent commits, new decisions,
  and discussion logs, and to flag or archive stale/contradictory docs;
- **reconcile**: after `ctxm update` changed an outline, or whenever project docs contradict each other.

Gaps and contradictions `librarian` returns go to the owner to settle; never invent answers.
