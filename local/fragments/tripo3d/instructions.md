## Tripo3D
- **Two separate credit pools — pick the right integration:**
  - **Tripo Studio subscription** (personal Free/Pro/Max): connect via **Tripo Studio MCP** (`https://msapi.tripo3d.ai/mcp`, Streamable HTTP + OAuth 2.1 browser sign-in, no API key). Draws from your personal Studio subscription credits.
  - **Tripo Developer API** (`tripo-cli` / Python SDK `tripo3d` v1.x on API v3): uses `TRIPO_API_KEY` from `developers.tripo3d.ai` and draws from a **separate** API balance (Studio web subscription credits do **not** transfer to API keys; API v2 is shut down).
- **Credit discipline:** Confirm estimated credit cost with the owner before running paid batches; test one piece first before fanning out. Remember MCP has no free retries and itemizes multi-step jobs (model, refine, texture, retopo, rig) separately.
- **Input quality first:** Prefer `image-to-model` or `multiview-to-model` from approved 2D references (clean neutral background, clear silhouette, T-pose/A-pose for riggable characters) over blind `text-to-model`.
- **Download immediately, never ship raw:** Tripo signed download URLs expire quickly and server outputs purge after 7 days. Save raw downloads to `{{ tripo_output_dir }}/` (git-ignored), record provenance (`task_id`, `model_version`, parameters, credits), and normalize in Blender (scale, `-Z forward / +Y up`, Principled BSDF materials, topology, named parts) before promoting into a piece or game repo.
- Full rules: `{{ agent_dir }}/rules/tripo3d.md`. Workflow & setup runbook: the `tripo3d` skill. Project config outline: `ctxm/outlines/tripo3d.md`.
