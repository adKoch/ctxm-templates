{% if tool_format == "antigravity" %}---
trigger: always_on
description: Tripo3D rules — Studio MCP vs Developer API credit separation, credit-budget guardrails, pipeline ordering, immediate archival, Blender normalization, and secrets hygiene.
---
{% endif %}# Tripo3D rules

## Billing & credit discipline
1. **Respect the two credit pools.** Tripo Studio web subscriptions (`Tripo-Studio-MCP` via OAuth at `https://msapi.tripo3d.ai/mcp`) and Tripo Developer API (`TRIPO_API_KEY` via `tripo-cli` or v3 SDK) have **separate** credit balances. Never assume web subscription credits will fund an API key, and never silently switch billing paths.
2. **Gate paid spend.** Before submitting a multi-step job or batch, state the planned steps and estimated credit cost and get the owner's approval. Validate settings on **one** piece before running a batch.
3. **No blind retries.** Tripo Studio MCP does not grant free retries, and composite operations are billed per step (generation, texturing, retopology, rigging, retargeting). If a generation misses the mark, diagnose the input image or prompt before re-running.

## Input & pipeline discipline
4. **Prefer reference images over text-only prompts.** Whenever a 2D concept, turnaround, or studio reference exists, use `image-to-model` or `multiview-to-model` with a clean, neutral background and unobstructed silhouette. For riggable characters, require a clean T-pose or A-pose.
5. **Follow strict pipeline order:**
   `generate` → `segment` (optional, for multi-part meshes) → `retopology` (`face_limit`, `quad`, Smart UV) → `rig-check` (free) → `rig` → `retarget` → `convert/export`.
   Run `retopology` *before* `rig` so skinning deforms clean topology, and pass the updated `model_url` (not the original generation `task_id`) into downstream steps that operate on modified meshes.
6. **Enable PBR explicitly.** Recent Tripo API/CLI versions default `pbr` to off; pass `pbr=true` whenever metallic/roughness/normal maps are needed.

## Archival, normalization & provenance
7. **Download immediately.** Signed download links expire quickly and Tripo purges task outputs after 7 days. Download `.glb`/`.fbx` artifacts to `{{ tripo_output_dir }}/` as soon as a task finishes.
8. **Record provenance.** For every kept asset (or piece that uses a Tripo base mesh), record `task_id`, `model_version`, input prompt or reference image path, key parameters (`pbr`, `quad`, `face_limit`, `rig_type`), and credit cost in the piece's `README.md` or a sidecar JSON manifest.
9. {% if tripo_reference_only == "true" %}**Reference-only clean-room provenance (never ship AI geometry or pixels).** Tripo `.glb`/`.fbx` outputs stay strictly inside `{{ tripo_output_dir }}/` as internal visual/proportion references only. Never copy, decimate, retopologize, or bake from Tripo meshes into `pieces/` or `ready/`; 0% of AI vertices, faces, UVs, or pixels may enter any shipped asset.{% else %}**Never ship raw AI output.** Unless the project's provenance policy restricts Tripo outputs to internal references only, every Tripo `.glb`/`.fbx` must pass through Blender cleanup before promotion:
   - apply rotation and scale transforms and align to engine axes (e.g. Godot `-Z forward`, `+Y up`);
   - verify `Principled BSDF` texture wiring and strip unintended emission maps;
   - verify polycount against the piece budget, clean up joints/weights if rigged, and keep an editable `.blend` source with named parts (never treat a raw download as an uneditable monolith).{% endif %}

## Secrets & external hygiene
10. **Never commit secrets or raw caches.** Keep `{{ tripo_output_dir }}/` and `.env` git-ignored. Never paste `TRIPO_API_KEY` or OAuth tokens into prompts, commits, logs, or tracked files.
