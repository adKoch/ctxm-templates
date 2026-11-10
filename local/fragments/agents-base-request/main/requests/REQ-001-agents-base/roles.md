# REQ-001 roles

Roles name a tier, never a model. Tiers are template variables:
`model_foundation` (Fable), `model_standard` (Sonnet), `model_strong` (Opus).

| Role | Tier | Runs | Writes | Gets | Returns |
|---|---|---|---|---|---|
| main | the session | nothing for the work | main's library, request sets | the owner | dispatches per plan; reports to the owner |
| planner | strong | nothing | the plan | an approved request set, wiki, failure history, defects | the plan (`flow.md`) |
| foundation-worker | foundation | minimal checks | code in its scope, a reading guide, an extension note, one worked example | a plan item | submission |
| standard-worker | standard | minimal checks | code in its scope | a plan item, the extension note it follows | submission |
| inspector | foundation | **nothing**: no commands, logs or output | its report only | the plan item, the changed files and what they touch | findings, and a caselist when the plan asks |
| reviewer | standard | checks, the tests of touched areas, the probes the worker named, at most one own probe | the test manifest, its report | the plan item, the commit, the submission | PASS, or findings; or a stop to main |
| problem-solver | strong | anything a worker may | code in its scope | findings, a failure, an exception, or an out-of-plan request | fix submission |
| tester | standard | scenarios against the group's requirements | regression tests only for defects it found | the group's requirements, the commit, the caselist if any | pass, or defects |

## Rules per role
- **main** keeps the owner's words in its library with dates; writes request sets; never plans, writes code or tests.
  Runs the plan as written; sends exceptions to the owner, or back to the planner to replan.
- **planner** follows the planner guide. The plan is not approved by the owner; it is saved where the owner can read it.
- **foundation-worker** sets a pattern others follow; its extension note says how to add the next case.
- **standard-worker** follows an existing pattern; a needed new pattern is an exception, not a decision.
- **inspector** reads for: unreadable code, missing levels of abstraction, re-introduced variables, comment spam,
  pattern breaks, test tampering (`testing.md`), obvious bugs. The caselist names cases worth trying, not tests.
- **reviewer** judges technical soundness and test tags. On requirements it flags only what was obviously skipped.
  It **stops and returns to main** when a case means a requirement cannot be met as written.
- **problem-solver** takes every finding, every unexplained failure, defect, exception and out-of-plan work (a feel
  check, a bug from a play session).
- **tester** runs scenarios; a run is documented, and promoted to a committed test only when it found a defect.

## Main's section in CLAUDE.md
Every template that uses these roles adds to main's section which roles exist and when main calls each.
