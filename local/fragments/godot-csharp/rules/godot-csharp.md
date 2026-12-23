{% if tool_format == "antigravity" %}---
trigger: always_on
description: Godot 4 (.NET / C#), xUnit, and JSON scenario coding rules.
---
{% else %}---
paths: ["**/*.cs", "**/*.csproj", "**/*.sln", "**/*.tscn", "**/*.tres", "**/project.godot"]
---
{% endif %}# Godot 4 (.NET / C#), xUnit, JSON Scenarios
On top of `{{ agent_dir }}/rules/clean-code.md`.

## Core and view
1. Game state and rules live in a pure C# class library (`*.Core`) with **zero `Godot.*` references**—never touching the
   scene tree, input devices, IO or the wall clock. Godot scenes, rendering, camera, audio and input are thin adapters
   around that core.
2. The core advances in fixed steps (`fixed_dt`, e.g. `1/60 s`) and never reads frame delta or `DateTime`/`Stopwatch`.
   All randomness comes from a seeded generator owned by the run (`new Random(seed)`).
3. Input enters the core as typed commands per tick, not device events. A scenario is a JSON file (`seed`, partial
   `state`, timed command `script`, `assert` checks); a digest of the core's state proves a deterministic replay.
4. Hot loops (e.g. 300–350 horde enemies): flat arrays/structs in the core and `MultiMeshInstance3D` in the view—never
   one `Node3D` per fodder entity or per-entity physics bodies in a hot path.

## C# and Godot 4 (.NET)
5. Enable `<Nullable>enable</Nullable>` and treat compiler warnings cleanly. No magic-string `GetNode("...")` chains:
   use `[Export]` references or cached child lookups in `_Ready()`.
6. Signals up, method calls down; one mechanism per job. Autoloads hold services, never mutable game state.
7. Drive core stepping and physics only in `_PhysicsProcess`; never step simulation in `_Process` (use `_Process` only
   for visual interpolation and VFX).
8. Keep `System.Text.Json` source-friendly DTOs for state and scenarios; compare floating-point vectors with a tolerance.
9. Format with `dotnet format` before committing; restructure instead of scattering `#pragma warning disable`.

## Tests and runs
10. Tier 1 (pure logic/formula unit tests) and Tier 2 (scripted headless JSON simulation scenarios) run via `dotnet test`
    (xUnit) with zero Godot dependency and millisecond execution. Keep an architecture test asserting `*.Core` has no
    `Godot.*` references.
11. Every headless Godot run (smoke test, screenshot, frame benchmark) runs under a timeout. A fresh worktree or clone
    builds (`dotnet build`) and imports before anything runs.
12. Commit `.uid` files next to new scenes/scripts; never commit `.godot/`, `bin/`, `obj/`, or `.mono/`.
13. A scene file and `project.godot` (autoloads, `InputMap`) have one editing item at a time.
14. Screenshots render headlessly, are never stored in the repository, and are judged at low resolution too.
