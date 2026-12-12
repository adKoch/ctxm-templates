# Outline: godot-csharp

## Core and view
Must cover: the pure C# rules core (`*.Core`, what it holds, what it never touches), the Godot `.NET` adapters around it,
the fixed tick step, seeded RNG, typed commands and the state digest; where hot loops are and their flat-array /
`MultiMeshInstance3D` layout.
Assumed: `*.Core` compiles and runs with zero `Godot.*` references.
Read by: planner, workers, inspector, reviewer, problem-solver

## C# conventions and traps
Must cover: nullable reference types, `[Export]` and cached node references, signals and calls, autoloads, `_PhysicsProcess`
stepping vs `_Process` interpolation, `System.Text.Json` scenario DTOs, float tolerance, `dotnet format` and analyzer rules.
Assumed: the project's `.editorconfig` and analyzer settings apply.
Read by: workers, inspector, reviewer, problem-solver

## Test pyramid and JSON scenarios
Must cover: Tier 1 unit tests (`dotnet test`), Tier 2 scripted headless JSON simulation scenarios (`seed`, `state`, `script`,
`assert`), architecture test guarding `*.Core` from `Godot.*` imports, and Tier 3 manual feel/visual checks.
Assumed: Tier 1 and Tier 2 are deterministic and run without Godot.
Read by: workers, reviewer, release-tester, problem-solver

## Project files and worktrees
Must cover: `.sln` / `.csproj` layout, `project.godot`, scene files, `.uid` files, `dotnet build` and Godot import per
worktree/clone, files one item may change at a time, ignored folders (`.godot/`, `bin/`, `obj/`).
Assumed: workers run in worktrees.
Read by: planner, workers, reviewer

## Headless runs and screenshots
Must cover: how to run `dotnet test`, the game, a JSON scenario replay, a probe and a screenshot; the timeout; GPU and
software rendering.
Assumed: every automated run is headless except frame benchmarks.
Read by: release-tester, problem-solver, reviewer
