## This repository: ctxm-templates

This repository is a [`ctxm`](https://github.com/adKoch/ctxm) template library — a collection of combinable agent workflows, coding rules, ITIL process layers, and presets — and it dogfoods `ctxm` on itself with both the `gemini` and `claude` presets side by side.

### Layout
- `local/templates/<name>/template.toml` — format-2 template manifests (`[template]`, `[variables]`, `[[entry]]`, and versioned `link = "<name>@<version>"` references).
- `local/fragments/<group>/...` — reusable Markdown, TOML, JSON, and script fragments referenced by templates.
- `local/presets/<name>.toml` — composable variable presets (`claude`, `gemini`, `chatgpt`, `opencode`, `pi`, `deepseek`).

### Working in this library
- Check library health before and after edits: `ctxm library status` (must report `no warnings` before pushing).
- Inspect a flattened template with `ctxm show <template>` (or `ctxm show <template> -p gemini`).
- Release a changed template with `ctxm template release <name> <version>`, then push the release commit and tag together (`git push --follow-tags origin main`).
- Authoring rules: `.gemini/rules/template-authoring.md` (Gemini) / `.claude/rules/template-authoring.md` (Claude).
