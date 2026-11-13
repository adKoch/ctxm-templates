## Game
- Logic stays out of the view, testable without the scene tree.
- Tunable values live in data, not in code.
- Tests only where a break can be named: in a lever, a defect or a rule line that already exists; a replay before a
  unit test. Each test starts with `catches: <the break>` and goes into its layer's folder for its domain. Your tests
  are candidates: leave them untagged, the reviewer tags them.
- Never change an existing test, expected value or replay to make it pass.
