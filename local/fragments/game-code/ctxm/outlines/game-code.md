# Outline: game-code

## Commands
Must cover: one command each for the minimal check, tests by tag, tagging a test, listing dormant tests by age, a
replay, a probe, a screenshot, running the game, the failure history; what each takes and how long it may run.
Assumed: every command runs headless and within 5 minutes.
Read by: all workers, reviewer, release-tester, problem-solver

## Domains and levers
Must cover: the domains (one per code folder of the game's model) and the wiki and test folders that mirror them;
the levers in the glossary, each with its meaning, the domains it crosses, where it was defined and retired names;
how a lever is proposed (the doc map), approved (a request set), merged, split and retired.
Assumed: a domain exists only as a code folder; a lever only by an approved request set.
Read by: main, planner, librarian, reviewer, workers

## Tests and tags
Must cover: the layers and their folders (`<layer>/<domain>/`) and when each runs; the three tags (`lever:`, `def:`,
`rule:`) and where they live; the four-question gate; what dormant means; the `catches:` line; how a candidate
becomes tagged; re-tagging after a lever or rule is retired; the cleanup of tests untagged through two releases.
Assumed: only the reviewer writes tags; untagged tests do not run; a check group over its time budget splits by
domain.
Read by: workers, reviewer, release-tester, problem-solver

## Failure history
Must cover: what a run logs, how to query it, the classes `new`, `caught`, `edited`, `flaky`, `regression on main`.
Assumed: the raw log stays local; counts are committed with the tags.
Read by: reviewer, problem-solver, planner

## Replays and probes
Must cover: how a scenario is recorded (seed, input), replayed and checked (state digest); how a probe is described
and run; when a probe becomes a committed replay (only when it found a defect).
Assumed: game logic runs headless and deterministically from a seed.
Read by: release-tester, problem-solver, reviewer

## Code rules
Must cover: the split between logic and view, the project's GDScript conventions, the lint setup, the Godot smells
the inspector reads for.
Assumed: logic is testable without the scene tree.
Read by: workers, inspector, problem-solver

## Feel and tuning
Must cover: where tunable values live, per lever; how a play session is handed off and how the owner reports it; how
a note becomes a change.
Assumed: tuning a value needs no code change.
Read by: main, planner, problem-solver

## Parallel work
Must cover: worktrees and the Godot import per worktree, which files only one item may change at a time.
Assumed: up to 3 workers at once.
Read by: planner, workers

## Art handover
Must cover: where assets arrive, naming, scale, import settings, placeholders until art exists.
Assumed: art comes from a separate pipeline.
Read by: workers, planner
