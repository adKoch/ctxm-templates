# Outline: art-godot-delivery

## Delivery contract
Must cover: `ready/guidelines/README.md` (axes, units, origin, front, clip names, materials, 2D export formats, per-kind
rules), `{{ marker_prefix }}<name>` marker conventions, and backwards-compatibility rules for re-delivering iterations
of existing `ready/` assets.
Assumed: `reference` pieces never enter `ready/`; promotion is a milestone, not final.
Read by: main, art-batch

## Automated verification
Must cover: `scripts/check-ready.sh <piece>`, the fenced `ready` block schema in piece READMEs, headless Godot
invocation inside `nix develop`, and what facts are checked (nodes, parents, markers, clips, bounds, triangles, draw
calls, texture sizes).
Assumed: `scripts/check-ready.sh` checks facts only, never taste.
Read by: main, art-batch

## In-game look preview
Must cover: how the viewer or render script reads lighting, colours, shaders, and camera settings from `{{ game_repo }}`
to produce an in-game look render beside the neutral viewer and cited studio references.
Assumed: nothing in the studio repo writes into `{{ game_repo }}`.
Read by: main, art-batch

## Delivery index and re-delivery history
Must cover: `ready/index/` format (piece, revision/iteration number, contract-change notes, nodes, markers, clips,
cost, cited studio references, source commit, promotion date) and how `{{ game_repo }}` consumes `ready/`.
Assumed: only main promotes files into `ready/` and updates `ready/index/`.
Read by: main
