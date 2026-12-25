---
name: tripo3d
description: How to connect AI agents to Tripo3D (Tripo Studio MCP with personal subscription OAuth or Tripo Developer API v3 / tripo-cli), run the generate-segment-retopo-rig-retarget pipeline, manage credits, and normalize outputs in Blender for game engines like Godot. Use whenever setting up Tripo3D, generating or processing 3D assets with Tripo, or troubleshooting Tripo MCP/CLI/API issues.
---
# Using Tripo3D with AI Agents

Tripo3D offers **two distinct integration paths** tied to **separate credit pools**. Choose the path that matches how the owner pays for credits.

| Path | Endpoint / Tool | Auth | Credit Pool | Best For |
| --- | --- | --- | --- | --- |
| **Tripo Studio MCP** *(recommended for Studio subscriptions)* | `https://msapi.tripo3d.ai/mcp` (Streamable HTTP) | OAuth 2.1 + DCR (browser sign-in, no API key) | Personal **Tripo Studio** subscription credits (Free/Pro/Max; Team unsupported) | Interactive agent workflows in Antigravity, Claude Code, Codex, Cursor, T3 Code |
| **Tripo Developer API v3** (`tripo-cli` / Python SDK `tripo3d`) | `api.tripo3d.ai/v3/...` (`tripo-cli` or `tripo3d` v1.x) | `TRIPO_API_KEY` from `developers.tripo3d.ai` | Separate **Developer API** top-up balance (Studio subscription credits do **not** transfer) | Headless scripts, Nix build pipelines, CI/batch automation |

> **API v2 notice:** Legacy `api.tripo3d.ai/v2/openapi` endpoints were deprecated and shut down. Always use **Tripo Studio MCP** or **API v3** (`tripo-cli` / `tripo3d` v1.x SDK).

---

## Setup Path A: Tripo Studio MCP (Subscription Credits)

Official repo: `https://github.com/Tripo-Developer/Tripo-Studio-MCP`
Endpoint: `https://msapi.tripo3d.ai/mcp` (Streamable HTTP, OAuth 2.1 with Dynamic Client Registration).

### 1. Register the MCP server in your client
- **T3 Code:** Register the Streamable HTTP server `https://msapi.tripo3d.ai/mcp` via `t3_mcp_server_update` (do not hand-edit `settings.json`).
- **Claude Code:**
  ```sh
  claude mcp add --transport http tripo-studio https://msapi.tripo3d.ai/mcp
  ```
- **Antigravity (`mcp_config.json`):** Add an HTTP MCP entry pointing to `https://msapi.tripo3d.ai/mcp` and complete the OAuth browser sign-in when prompted.
- **Official upstream companion skill (optional):**
  ```sh
  npx skills add Tripo-Developer/Tripo-Studio-MCP --skill tripo-studio-mcp
  ```

### 2. Authorize via OAuth
Complete the one-time browser sign-in into your personal Tripo Studio account. Verify the Tripo MCP tools appear in your session before running any paid generation.

### 3. Subscription MCP Gotchas
- **Personal accounts only:** Works on Free and paid personal plans; **Team** accounts are not supported on Studio MCP.
- **Itemized billing & no free retries:** Multi-step generations appear as separate line items (modeling, refining, texturing), and web free-trial/free-retry allowances do not apply through MCP.

---

## Setup Path B: Developer API v3 (`tripo-cli` & Python SDK)

Use this path when running scripted pipelines with a separate Developer API credit balance (`developers.tripo3d.ai`).

### CLI (`tripo-cli`, requires Node.js 20+)
```sh
npm install -g tripo-cli
export TRIPO_API_KEY="<key-from-developers-portal>"   # never commit
```

Common commands:
```sh
# Text-to-model with explicit model version, PBR, face limit, and quad topology
tripo make "A weathered sci-fi supply crate" \
  --model tripo-3.1 \
  -p pbr=true -p face_limit=10000 -p quad=true

# Chained pipeline: generate -> texture -> rig
tripo make "A stylized bipedal mech in A-pose" --then texture,rig

# Poll / inspect latest task
tripo task watch @last

# Convert format (GLB, FBX, OBJ, USDZ, STL, 3MF)
tripo model convert model.glb --format FBX
```

### Python SDK (`tripo3d` v1.x, async)
```python
from tripo3d import TripoClient

async with TripoClient() as client:  # reads TRIPO_API_KEY
    task_id = await client.image_to_model(
        image="concept.png",
        model_version="v3.1-20260211",
        pbr=True,
        face_limit=12000,
        quad=True,
    )
    # Wait/poll (~2s interval; typical 10-120s), then download immediately.
```

---

## End-to-End 3D Asset Pipeline

Always run stages in this order:

1. **Prepare input:**
   - Prefer `image-to-model` or `multiview-to-model` (front/side/back) from approved studio concepts over `text-to-model`.
   - Use a single subject on a plain/neutral background with crisp silhouette and even lighting; use T-pose or A-pose for characters that will be rigged.
2. **Generate (`text-to-model` / `image-to-model` / `multiview-to-model`):**
   - Pass `pbr=true` if PBR maps (albedo/metallic/roughness/normal) are desired (defaults to off in recent versions).
   - Pick `model_version` deliberately (e.g. `v3.1` / `v3.5` / P-series for game-ready quad structures).
3. **Segment (optional — `segmentation` / smart-segment):**
   - Split compound props/characters into logical sub-meshes early if parts need independent editing or naming.
4. **Retopologize (`retopology`):**
   - Apply target `face_limit` (e.g. `5000`–`15000` for gameplay assets) and `quad=true` + Smart UVs **before** rigging.
5. **Validate & Rig (`rig-check` → `rig` → `retarget`):**
   - Call `rig-check` first (free) to verify mesh riggability and skeleton type (`biped`, `quadruped`, etc.).
   - Pass the post-retopology **`model_url`** (not an earlier `task_id`) into `rig` if the mesh was modified.
   - Apply `retarget` for preset clips (`idle`, `walk`, etc.) when needed.
6. **Download immediately to `{{ tripo_output_dir }}/`:**
   - Signed download URLs expire quickly and Tripo purges task files after **7 days**.
   - Save a sidecar `<task_id>.json` (or note in the piece's `README.md`) recording `task_id`, `model_version`, input prompt/image, parameters, and credits spent.

---

## Blender Normalization (Before Game / Studio Promotion)

Never drop a raw Tripo download straight into a game repo. Normalize it via Blender (scripted or interactive) and save an editable `.blend`:

1. **Orientation & scale:** Align to target engine axes (Godot: `-Z forward`, `+Y up`), set real-world scale in meters, and apply rotation & scale transforms (`bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)`).
2. **Materials:** Check `Principled BSDF` connections (Base Color, Metallic, Roughness, Normal); remove unintended AI Emission links.
3. **Topology & parts:** Verify triangle/quad count against the piece budget; separate and rename meshes into the project's named-part hierarchy (if using `art-studio` / `art-godot-delivery`).
4. **Rig & weights (if rigged):** Verify bone names, rest pose, and joint weight smoothing; add collision bounds or markers (`art_*` sockets) in Blender rather than relying on raw mesh trimesh collisions in-engine.
5. **Re-export:** Export clean `.glb` with embedded textures and keep the `.blend` + provenance metadata in the piece's `source/` folder.

---

## Troubleshooting

- **"Insufficient balance" despite an active Tripo Studio subscription:** You are calling the Developer API (`TRIPO_API_KEY` / `tripo-cli`) instead of Tripo Studio MCP (`https://msapi.tripo3d.ai/mcp`). Switch to Studio MCP for subscription credits, or top up separately at `developers.tripo3d.ai`.
- **OAuth fails on Studio MCP:** Confirm you are signing into a **personal** Tripo Studio account (Team accounts are not supported on Studio MCP).
- **404 / expired download URL:** Re-fetch the task status to obtain a fresh signed URL (within 7 days of creation); after 7 days the remote output is purged.
- **Rigging fails or uses un-retopologized mesh:** Run `rig-check` first and pass the retopologized `model_url` instead of the raw generation `task_id`.
- **Flat/plastic shading:** Verify `pbr=true` was passed and check `Principled BSDF` roughness/metallic/emission wiring in Blender.
