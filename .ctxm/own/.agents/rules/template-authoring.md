---
trigger: always_on
description: Rules for authoring format-2 ctxm templates, composable presets, versioned links, and clean library releases.
---
# Template Authoring Rules

1. **Format 2 manifests.** Every template uses `format = 2` with `[variables]` for tool-specific paths (`agent_dir`, `instructions_file`) so presets (`claude`, `gemini`, `chatgpt`, `opencode`, `pi`, `deepseek`, `antigravity-cli`, `antigravity-app`) work without duplicating templates.
2. **Composable presets live in `local/presets/`.** Keep tool-path and model-tier presets in `local/presets/<name>.toml` rather than hardcoding tool names inside fragments.
3. **Explicit versioned links.** Every `link = "<name>@<version>"` pins a released version whose tag exists on `origin`. Never link to an unreleased template or a local-only tag.
4. **Clean library status.** `ctxm library status` must report `no warnings` before pushing: no unreleased templates, no templates modified since their latest release without a follow-up release, and no links to outdated versions.
5. **Release commits and tags travel together.** Use `ctxm template release <name> <version>` and push with `git push --follow-tags origin main`, then verify the tag appears in `git ls-remote --tags origin`.
6. **Small, focused fragments.** Each fragment owns one concern and uses the right merge type (`markdown-merge`, `toml-merge`, `json-merge`, `append-unique`, `replace`) so multiple templates and the project's own layer combine cleanly.
7. **No private or environment-specific content.** Never put secrets, local paths, personal emails, or machine-specific assumptions in templates, fragments, or presets.
