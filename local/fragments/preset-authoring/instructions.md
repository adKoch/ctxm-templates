## Preset authoring
- When adding or updating a tool preset in `local/presets/` or adapting a template's rules, hooks, or subagents for another AI coding tool (`antigravity-cli`, `antigravity-app`, `claude`, `gemini`, `chatgpt`, `opencode`, `pi`), use the `preset-authoring` skill.
- Every variable referenced in a fragment or `target` expression must have a safe default in the template's `[variables]` table (MiniJinja runs in strict mode).
- Verify both existing and new presets with `ctxm show <template> -p <preset>`, a dry-run apply in a temporary directory, and `ctxm library status` (`no warnings`).
