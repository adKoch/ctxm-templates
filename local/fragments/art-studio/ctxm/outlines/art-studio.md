# Outline: art-studio

## Studio references and style bible
Must cover: where internal studio references live (2D concepts, colour palettes, material swatches, proportion/hero
models), how pieces cite them, and how consistency is checked side-by-side.
Assumed: both 2D and 3D pieces can act as studio references or deliverables.
Read by: main, art-batch

## Interactive viewer and feedback
Must cover: the script that builds or serves the local interactive viewer, how it supports explode/isolate/labels,
animations and playback speed, scale and scale helpers (1 m cube / 1.8 m figure), layers, live variables, round
comparison, and studio-reference comparison; where part-tagged feedback is saved and read back; optional artifact
server publishing if configured.
Assumed: the viewer runs locally without proprietary tool lock-in.
Read by: main, art-batch

## Piece layout and build scripts
Must cover: folder structure for 2D and 3D pieces, piece README format (role, cited studio references, parts list,
size/budget), build/render scripts under `scripts/`, and how round history is kept alive for perpetual iteration.
Assumed: every build and render runs through project scripts inside `nix develop`.
Read by: main, art-batch

## Decisions, notes and external references
Must cover: `decisions/DEC-nnn-<slug>.md`, `notes/README.md`, and `{{ external_refs_dir }}/` for non-hidden,
git-ignored external references with attribution rules.
Assumed: external reference geometry and images are never committed or shipped.
Read by: main, art-batch
