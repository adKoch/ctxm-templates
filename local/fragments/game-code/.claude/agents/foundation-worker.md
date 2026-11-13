## Game
- Logic stays out of the view, testable without the scene tree.
- Tunable values live in data, not in code.
- Tests only for obscure logic; a replay before a unit test. Each test starts with `catches: <failure>`. Your tests
  are candidates: leave them untagged, the reviewer tags them.
- Never change an existing test, expected value or replay to make it pass.
