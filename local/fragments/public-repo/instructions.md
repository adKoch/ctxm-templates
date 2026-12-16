## Public presence
- Strangers read this repo: colleagues, friends, and people deciding whether to trust or hire the owner. What they can
  check without running anything is the first impression, and it is the owner's way of working being judged with the
  code, not only the code.
- A public repo is **alive** by what a stranger can see, not by intent. Every signal has a maximum age; past it, the
  signal is a defect to report to the owner, not a matter of taste.

  | Signal | Where a stranger sees it | What keeps it true | Max age |
  |---|---|---|---|
  | Last commit | the repo's home page | any pushed work | 90 days |
  | Release and its tag | the Releases page, `git tag` | the release pushed with its tag | 90 days |
  | README first screen | the top of the page | says what this is, for whom, how to run it | every release |
  | Quickstart | the README, `docs/` | run from a fresh clone with the documented commands | every release |
  | Docs links | `docs/` | checked on every rename | on rename |
  | Issues | the Issues tab | answered or closed with a reason | 14 days |
  | License | the repo root | written before the repo is public | never |

- **A release is not released while its tag is local.** The release commit and its tag are pushed together, in the same
  push. A version that only exists on one machine breaks every file, template or document that names it.
- **The README's first screen** answers what this is, who it is for and how to run it. Nothing further down repairs a
  first screen that does not.
- **No claim that ages:** "actively maintained" is shown by the signals, never written. No roadmap, no dates, no
  "coming soon". A finished repo says so and is archived.
- **A public tree without a license is all rights reserved.** The license is present before the repo is flipped, and the
  README names it.
- **Public security hygiene:** keep `SECURITY.md` in the root, enable private vulnerability reporting (so advisory links
  work), secret scanning with push protection, and dependency vulnerability alerts, and use minimal `permissions:` in CI
  workflows.
- **The stranger test** precedes any push that touches a README, docs, a release or the license: a fresh clone in a
  temporary directory, only the documented commands, then the first screen read as someone who has never seen the repo.
- Full rules: `{{ agent_dir }}/rules/public-repo.md`. Procedure and commands: the `public-repo` skill.
