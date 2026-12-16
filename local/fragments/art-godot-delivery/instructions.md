## Delivery to the game (Godot)
- **Promotion to `ready/` (not final).** Only `deliverable` pieces enter `ready/` (`.glb` for 3D; agreed export formats
  for 2D textures/sprites/sheets), committed so `{{ game_repo }}` needs no source tools. Only main promotes files there,
  and only after owner sign-off on that iteration. `reference` pieces never enter `ready/`.
- **Re-iteration keeps the contract stable.** Promoting a piece to `ready/` never freezes it: returning later for a
  better iteration is expected. By default, re-deliveries preserve existing game-facing node names,
  `{{ marker_prefix }}<name>` markers, origin/scale, and animation clip names so `{{ game_repo }}` updates cleanly.
  Any breaking contract change is an explicit owner decision announced to the game.
- **Automated gate.** `scripts/check-ready.sh <piece>` must pass before every initial promotion and every re-delivery,
  checking the piece README's fenced `ready` block against headless Godot.
- **Judge in the game's look.** Show a Godot render using the lighting, colours, shaders, and camera read from
  `{{ game_repo }}` alongside the neutral viewer and cited studio references.
- **Nothing here writes into `{{ game_repo }}`.** The game imports from `ready/` and `ready/index/` with its own script.
- Full rules: `{{ agent_dir }}/rules/art-godot-delivery.md`. Bootstrap outline: `ctxm/outlines/art-godot-delivery.md`.
