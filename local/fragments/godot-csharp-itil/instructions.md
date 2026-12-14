## Godot (C#): shared resources (itil)
Pure `dotnet test` runs and headless Godot screenshots run side by side, one per worktree; these do not, and run only
under a reservation (the itil skill, Shared resources):
- **`bench`**: a run whose numbers depend on the machine being quiet (benchmarks, 350-enemy frame-time or load probes).
  Reserve it for the run's budget; a result measured without it is not a result.
- **`display`**: a run that opens a window or the game (a windowed e2e run, a play-test, a play session with the owner),
  so two never fight for the screen, input and GPU.
Main creates each as a `resource` record (`--set kind=machine`) the first time the project has such a run.
