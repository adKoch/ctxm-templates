## Coding
- Follow `.claude/rules/clean-code.md`. Ask of every function: what is its one purpose, and does its name hide an
  effect?
- Copy the nearest existing pattern; never invent a second way. An effect you need becomes its own named function.
- Tests only where a break can be named, in a behaviour, a defect or a rule line that already exists. Start each with
  `catches: <the break>`, put it in its layer's folder for its domain, and leave it untagged: the reviewer tags it.
- Never change an existing test, expected value or fixture to make it pass.
- Run only the project's minimal check, through its scripts.
