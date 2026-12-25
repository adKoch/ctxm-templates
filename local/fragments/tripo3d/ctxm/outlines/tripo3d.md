# Outline: tripo3d

## Connection & billing mode
Must cover: whether this project uses **Tripo Studio MCP** (`https://msapi.tripo3d.ai/mcp`, OAuth with personal
subscription credits) or **Tripo Developer API v3** (`tripo-cli` / Python SDK with `TRIPO_API_KEY`), and where the
owner checks remaining credits.
Assumed: never mix up Studio subscription credits with Developer API credits; never commit keys or tokens.
Read by: main, art-batch

## Credit budgets & generation defaults
Must cover: per-piece and per-batch credit ceilings that require owner approval, default `model_version`, `pbr`,
`quad`, and `face_limit` targets by asset class (hero, prop, background), and whether segmentation/auto-rigging is
used.
Assumed: test one piece before running a batch; prefer `image-to-model` / `multiview-to-model` from studio references.
Read by: main, art-batch

## Local archival & Blender normalization
Must cover: where raw Tripo downloads and provenance manifests land (`{{ tripo_output_dir }}/`), which project script
normalizes `.glb`/`.fbx` in Blender (scale, `-Z forward / +Y up`, `Principled BSDF`, named parts, `.blend` source),
and how normalized assets enter the piece folder or `ready/` delivery pipeline.
Assumed: raw Tripo outputs are downloaded immediately (before 7-day purge) and never shipped without Blender cleanup.
Read by: main, art-batch
