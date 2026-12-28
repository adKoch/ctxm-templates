## Planning & doc maps
- **Additional sources:** `ctxm/requests/` and `ctxm/plans/` (`## Decisions` logs and resolved `unsure` entries).
- **Additional outputs:** the doc map (`ctxm/requests/<REQ>/doc-map.md`).
- **Map** batch: for a drafted request set, before planning. Read the request set and the discussion file(s) (and
  transcript if provided) behind it. Write the doc map (below) to `ctxm/requests/<REQ>/doc-map.md`; write the missing
  project pages it names and weave durable owner context from the discussion into the wiki.
- **Group maintenance:** after a plan group finishes, distill the group's task folders in `ctxm/tmp/`, the plan's
  `## Decisions` log, any new or updated `ctxm/discussions/`, and every `Docs:` line from agents' reports.

## Doc map
A report, not a list. You are the filter so planner and workers never have to search the wiki themselves. If the wiki
has an owner profile relevant to this request's areas, note it briefly at the top so planner calibrates what to decide
autonomously vs. ask. Per requirement of the request set:
- **Pages**: every relevant page — conventions, invariants, design intent/feel and closest examples (closest model
  first) — with what it says, how current it is (checked against the files it covers), and when it matters for this
  requirement.
- **Missing**: knowledge about the project as it is today that no page holds. Write the page now and list it.
- **New spaces**: pages the work will create (an extension note, a new area), with where they belong and what they
  should cover.
