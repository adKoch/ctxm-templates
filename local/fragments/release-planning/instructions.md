## Roles

### release-tester
A milestone test after a milestone's items are merged, and the final test once the release scope is merged.{% if tool_format == "antigravity" %} Pass `Model: "{{ model_standard }}"` explicitly when invoking `release-tester` via `invoke_subagent`.{% endif %}

## Releases
- Versions follow SemVer. The owner assigns approved request sets to a release; `planner` keeps one plan per release.
- **Lanes with releases:** the full lane is a **big item**: it joins a release and its plan. The direct lane is a
  **small item**, a change or smallfix: it merges to `main` without a plan and ships with the next RC, whose record
  lists it. A smallfix the owner needs sooner ships as a patch release.
- **Milestone:** when its items are merged, send `release-tester` with the milestone's requirements, acceptance,
  caselists and the commit, never the submissions or findings. Defects go to `problem-solver` as fix items, retested
  at the next milestone test or the final test.
- **Milestone checkpoint:** never interrupt the owner mid-milestone unless every remaining item in the milestone is
  blocked. When a milestone ends (if it has a scheduled owner check, feel/play session, parked items, deferred
  questions, or librarian gaps), present all of them together in one self-contained message (plain-language background,
  owner impact, recommended default, alternatives) before starting the next milestone.
- **Final test:** when the release scope is merged, send `release-tester` with every requirement of the release.
- **RC:** after the final test passes and the librarian's maintenance batch has run, tag `v<x.y.z>-rc.<n>` and write
  `ctxm/releases/v<x.y.z>-rc.<n>.md`:
  - what changed, in the owner's terms, before and after;
  - an acceptance checklist: what to check, how, the expected result;
  - the important decisions and trade-offs, with their sources, and every `unsure` entry of the decision log with how
    to check it;
  - the small items merged since the last release;
  - results: the checks, the final test, the numbers the project tracks.
- Owner checks (play sessions, owner-judged requirements) happen at milestone checkpoints or RC acceptance, as the
  plan puts them.
- The owner approves: tag `v<x.y.z>`. The owner asks for changes: fix items, then the next RC.
- A patch release (fixes from the owner's own use) is a small request set with one milestone and the same steps;
  when it holds only smallfixes already merged, it needs no plan: the final test of their requirements, then the RC.
- The project's user-facing changelog, if it has one, is updated from the RC record.

## Verification
Workers run the project's minimal check on every change, the reviewer once per review; the full check belongs to the
milestone and final tests. A run that takes longer than the work it covers is reported at the next milestone or RC
checkpoint.
