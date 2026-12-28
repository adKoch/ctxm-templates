{% if tool_format == "antigravity" %}---
trigger: always_on
description: Art studio rules — 2D/3D roles and lifecycle, named parts, feedback-driven subdivision, interactive viewer, batches, and references.
---
{% endif %}# Art studio rules

## 2D and 3D pieces, roles and lifecycle
- **Media:** Both **2D concept art** (turnarounds, style sheets, colour/material studies, paintovers, sprites/textures)
  and **3D objects** (blockouts, hero models, props, animated characters) are first-class pieces. A 2D concept often
  anchors a 3D build, and a 3D blockout or render often anchors a 2D paintover.
- **Roles:** Every piece's README declares its role:
  - `reference` — an internal studio anchor used to keep other pieces consistent (silhouette, proportions, palette,
    material language, lighting mood). Never promoted into game delivery.
  - `deliverable` — a piece iterated toward game delivery.
- **Folder layout:** Each piece lives in its own folder, named after it, holding its `README.md`, its editable source
  (`make.py`, `.blend`, layered 2D files, shaders, or scripts that build it), its viewer config/data, and its round
  history. Keep generated caches out of git.
- **Perpetual iteration:** Nothing is ever "finally done". Accepting a round or promoting a piece means *"good enough
  for now"*. Returning to an earlier piece weeks later to refine proportions, materials, topology, or detail as the
  game and art direction mature is expected. Never discard editable source or collapse the part tree after a
  milestone.

## Named parts and feedback-driven subdivision
- **Stable names:** Everything is built from **named parts**: stable lowercase, hyphenated names, nested as
  `<piece>/<part>` (`twin-turret/barrel-left/muzzle`). A name is never reused for something else. A variant is a named
  part too: `<part>@<variant>` (`barrel-left@b`).
- **One name everywhere:** Use the exact same name in the function/node/layer that builds the part, its object and
  label in the viewer, the piece's README (a parts list, one line per part: name, what it is, its size), feedback
  notes, decisions, and references.
- **2D follows the same rule:** Each piece of a series has a name (`enemy-concepts/03-hooded-sentinel`), artwork is
  organized into named layers/regions (e.g., `silhouette`, `armor/pauldrons`, `palette/accents`, `callouts`), and
  callouts on a sheet name the part they point at.
- **Subdivide where feedback lands:** Named parts exist to make feedback structured and actionable. When a part
  receives comments or critique from the owner, **split the commented area into finer named sub-parts**
  (`<piece>/<part>/<subpart>` in 3D, or finer named layers/detail callouts in 2D) before or during the next round,
  rather than tweaking a coarse monolith. Keep uncontested areas coarse until they need attention.

## Interactive viewing and feedback
- **Viewer experience:** Present every piece or series in an easily viewable, **interactive local web viewer** (e.g. a
  self-contained HTML/Three.js viewer for 3D and layered HTML/canvas viewer for 2D, generated or served by the
  project's scripts). If the environment also provides an interactive artifact server, publish the same viewer there
  in place so its link stays stable across rounds; never depend on a single proprietary tool API.
- **Required viewer controls:**
  - **Parts & explode:** parts list with one-click isolate, **explode** slider/toggle (with part labels), and reset.
  - **Animations (when present):** clip selector, play/pause/scrub timeline, and **playback speed** control.
  - **Scale:** live **scale** adjustment alongside toggleable scale helpers (1 m cube, 1.8 m figure, or game-unit grid).
  - **Layers:** toggleable visibility layers (2D: sketch, line, flat colour, shading, callouts, annotations; 3D:
    wireframe, collision/bounds, sockets/markers, LODs, detail/trim layers).
  - **Variables:** live controls for piece parameters (materials, colour palettes, lighting presets, shader/procedural
    variables) so the owner can explore variations without waiting for a rebuild.
  - **Comparison:** switch between rounds (side-by-side with earlier rounds) and compare **side-by-side against cited
    studio references**.
- **Series gallery:** A batch/series opens as a gallery grid of its named pieces, each opening its own interactive view
  so the owner can mark up the whole series in one pass.
- **Part-tagged feedback:** Save the owner's markup notes tagged by part name (in the viewer's structured JSON/markdown
  feedback export or store). Before starting the next round, read every note and carry it into the round verbatim by
  part name.
- **In the chat:** Share only the viewer path/link, what changed by part name (in a few lines), the 2–3 things to look
  at, and any specific questions tied to part names. Keep detail inside the viewer and piece README.

## Batches
- Write one brief for the whole series: the owner's words, the **studio references** every piece must stay consistent
  with, what every piece must share, what varies, each piece's role (`reference` or `deliverable`), its folder, and how
  it is viewed.
- Delegate one piece per `art-batch` agent in parallel.
- When agents report, inspect every piece yourself against the brief and studio references, fix what is plainly wrong,
  and assemble the series gallery. State clearly if any piece failed and was redone or dropped; the owner chooses among
  the rest.

## Consistency and references
- **Studio references (consistency anchors):** Approved 2D concepts, colour palettes, material swatches, proportion
  charts, and hero reference models live in the repo (e.g., `references/` or pieces marked `role: reference`). Every
  piece's README and every batch brief **must cite the studio references** it follows.
- **Consistency check:** Before showing a round to the owner, compare the piece side-by-side against its cited studio
  references in the viewer—checking silhouette, proportions, scale, colour/value hierarchy, material language, and
  detail density—and fix obvious drift.
- **External references (learning only):** External images, models, or docs are for study only: keep numbers and words
  (proportions, part names, construction notes), never their geometry or pixels. Nothing is traced, copied, or shipped;
  external reference files stay in `{{ external_refs_dir }}/` (non-hidden so normal backups include them, git-ignored so
  they are never committed or shipped). Name every external source (link, title, date); keep quotes under 15 words and
  attributed; include an external image only as a link or a small thumbnail with its licence.

## Decisions, notes and performance
- **Decisions:** Record the owner's decisions in `decisions/DEC-nnn-<slug>.md` (context, decision, the owner's words,
  and affected pieces/references). Settle non-taste details yourself and list your assumptions in the round's changes.
- **Notes:** Record reusable studio lessons (techniques, shaders, rig traps, what failed) in short topical pages under
  `notes/`, linked from `notes/README.md`. Keep them few and true; delete what stopped being true.
- **Performance:** Performance is a guard, not a goal. Avoid choices that make the game slow to load or run (needless
  density, excessive draw calls, oversized textures). Every piece's README states its budget/size (triangles, parts,
  textures/layers). No optimization work for its own sake.
