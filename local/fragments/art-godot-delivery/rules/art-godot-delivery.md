{% if tool_format == "antigravity" %}---
trigger: always_on
description: Godot art delivery rules — milestone promotion into ready/, contract stability, part-name mapping, markers, and check-ready verification.
---
{% endif %}# Godot art delivery rules

## Promotion and perpetual re-delivery
- **Deliverables only:** Only pieces marked `role: deliverable` are promoted into `ready/` (`.glb` for 3D models;
  agreed export formats such as `.png`/`.webp`/atlas sheets for 2D game assets), committed so `{{ game_repo }}` needs
  no Blender or 2D authoring tools. Pieces marked `role: reference` never enter `ready/`.
- **Main promotes, never writes into `{{ game_repo }}`:** Only main copies an exported asset into `ready/`, and only
  after the owner approves that iteration. The game pulls from `ready/` with its own import script.
- **Promotion is a milestone, not the end:** Delivering a piece into `ready/` does not freeze it. Keep its editable
  source, named parts, viewer, and round history intact so later iterations can improve silhouettes, topology,
  materials, textures, or animations as the game matures.
- **Backwards-compatible re-delivery by default:** When promoting a new iteration of an already-delivered piece,
  preserve the existing game-facing contract—node names, `{{ marker_prefix }}<name>` markers, origin, axes, scale, and
  animation clip names—so `{{ game_repo }}` absorbs the upgrade with zero code breakage.
- **Breaking contract changes:** Renaming or removing a delivered node, marker, or animation clip, or changing origin
  or scale, is an owner decision (`decisions/DEC-nnn-<slug>.md`) and must be announced explicitly in the round's
  changes and in `ready/index/`.

## Contract, part mapping and markers
- **The contract (`ready/guidelines/README.md`):** The project's own specification of axes, units, origin, forward
  direction, animation clip names, material/texture rules, 2D export formats, and per-kind expectations. Changes to it
  are owner decisions announced to the game.
- **Part names reach the game (without fighting feedback subdivision):**
  - Any part the game moves, swaps, animates, or attaches to (a turning barrel, a socket, a variant) stays its own node,
    named as the part.
  - Static parts—and finer sub-parts created during feedback-driven subdivision—may be joined into a single mesh or
    into their parent game node for performance. The piece README's parts list states, for every part and sub-part,
    either the node it is or the mesh/parent node it was joined into.
- **Markers:** Named points and metadata the game reads (sockets, muzzles, hit/shot frames, attachment anchors) are
  named `{{ marker_prefix }}<name>` as an extras key on the node they belong to or as a child node of it, per the
  contract. List every marker with its node in the piece README. A marker delivered before the prefix existed keeps its
  name because the game relies on it.

## Automated checks and in-game look
- **`scripts/check-ready.sh <piece>`:** Must pass before every initial promotion and every re-delivery into `ready/`.
  It reads the fenced `ready` block of the piece's README (export file, required nodes and parents, markers, animation
  clips, bounds/scale, triangles, draw calls, texture sizes; exact form defined in `ready/guidelines/README.md`) and
  verifies facts—never looks—against the exported asset as headless Godot loads it. Write this script before the first
  delivery if the project does not have it yet.
- **Looks are judged in the game's look:** For anything whose colour, lighting, material, or shader matters, render the
  piece in Godot using the lighting, colours, shaders, and camera read from `{{ game_repo }}`, and show that render in
  the viewer alongside the neutral render and the cited studio references.

## Delivery manifest (`ready/index/`)
- Maintain an entry in `ready/index/` for every delivered file:
  - piece name and media kind (2D/3D)
  - revision / iteration number (incremented on every re-delivery) and whether the game contract changed
  - exported nodes, markers, and animation clips
  - budget/cost (triangles, draw calls, texture/atlas dimensions)
  - cited studio references used for consistency
  - source commit and promotion date
