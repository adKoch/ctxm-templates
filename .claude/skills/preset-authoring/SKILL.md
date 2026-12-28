---
name: preset-authoring
description: How to create and maintain ctxm tool presets and multi-tool fragments across Antigravity CLI/App, Claude Code, Gemini CLI, Codex/ChatGPT, OpenCode, and Pi — including discovery paths, mandatory rule frontmatter, hook schemas and I/O contracts, subagent frontmatter and tool names, and verification steps. Use whenever adding or fixing a preset in local/presets/ or making a template work with another AI coding tool.
---
# Authoring ctxm Tool Presets & Multi-Tool Fragments

`ctxm` format-2 templates render `target` paths and `render = true` fragments with **MiniJinja** (`UndefinedBehavior::Strict`). Every variable used in a fragment or target **must** have a default in the template's `[variables]` table so presets that omit it keep working.

## Standard Preset Variables

| Variable | Default (Claude) | Purpose |
| --- | --- | --- |
| `agent_dir` | `.claude` | Customization directory (`.claude`, `.agents`, `.gemini`, `.codex`, `.opencode`, `.pi`) |
| `instructions_file` | `CLAUDE.md` | Root instructions file (`CLAUDE.md`, `GEMINI.md`, `AGENTS.md`) |
| `tool_format` | `claude` | Tool-specific schema selector (`claude`, `antigravity`, ...) for conditional rendering (`{% if tool_format == "antigravity" %}`) |
| `hooks_file` | `settings.json` | Relative path inside `agent_dir` for hooks config (`settings.json` for Claude Code, `hooks.json` for Antigravity) |
| `model_foundation`, `model_standard`, `model_strong`, `model_inspector`, `model_batch` | *(template default)* | Model tier assignments |

Keep tool-path presets and model-tier presets composable (for example `-p claude,deepseek`).

---

## Tool-by-Tool Discovery & Contract Reference

### 1. Google Antigravity CLI (`antigravity-cli`) & App (`antigravity-app`)

- **Preset values:** `agent_dir = ".agents"`, `instructions_file = "GEMINI.md"`, `tool_format = "antigravity"`, `hooks_file = "hooks.json"`, and explicit Carbon/Neon model tiers (see table below).
- **Root instructions:** `GEMINI.md` or `AGENTS.md` (and `.agents/GEMINI.md` / `.agents/AGENTS.md`) are always active without frontmatter.
- **Skills:** `.agents/skills/<name>/SKILL.md` (scanned one level deep). Requires YAML frontmatter with `name` and `description`.
- **Rules (`.agents/rules/*.md`):**
  - Scanned one level deep (flat).
  - **YAML frontmatter with `trigger` is mandatory.** Any `.agents/rules/*.md` file missing frontmatter or using an invalid `trigger` is **silently discarded**.
  - Valid `trigger` values: `always_on`, `model_decision` (requires `description`), `glob` (requires `globs`), `manual`.
  - Gate frontmatter in shared fragments with `{% if tool_format == "antigravity" %}`:
    ```markdown
    {% if tool_format == "antigravity" %}---
    trigger: always_on
    description: Short summary of when this rule applies.
    ---
    {% endif %}# Rule Title
    ```
- **Hooks (`.agents/hooks.json`):**
  - Filename is `hooks.json` (NOT `settings.json`).
  - Top-level keys are **hook names** (merged across configs), not `"hooks"`:
    ```json
    {
      "my-hook": {
        "PreToolUse": [
          { "matcher": "edit_file|write_file", "hooks": [{ "type": "command", "command": "..." }] }
        ],
        "PreInvocation": [
          { "type": "command", "command": "..." }
        ]
      }
    }
    ```
  - `PreToolUse` and `PostToolUse` are grouped (`matcher` + `hooks`); `SessionStart`, `PreInvocation`, `PostInvocation`, `Stop` are flat lists of handler objects.
  - **Tool names** (lowercase, no prefix): `read_file`, `edit_file`, `write_file`, `run_command`, `invoke_subagent`, `send_message`.
  - **Working directory gotcha:** Hook commands execute with `$PWD` set to the directory containing `hooks.json` (`.agents/`), NOT the project root. Read the project root from `stdin` (`.workspacePaths[0] // .cwd`) or fall back to parent of `.agents`.
  - **I/O contract (camelCase protojson, strict):**
    - Stdin has `hookEventName`, `cwd`, `workspacePaths`, and for tool events `toolCall.name` and `toolCall.args` (e.g. `toolCall.args.Path`).
    - Non-zero exit codes in workspace hooks **fail open** (they do NOT block).
    - To **block** `PreToolUse`: exit `0` and emit `{"decision": "deny", "reason": "..."}` on `stdout`. To allow: emit `{}`.
    - To **inject a warning** on `PreInvocation` / `SessionStart`: exit `0` and emit `{"injectSteps": [{"systemMessage": {"systemMessage": "..."}}]}` on `stdout`. Debounce with a state file because `PreInvocation` fires before every model call.
- **Custom subagents (`.agents/agents/<name>.md` or `<name>/agent.md`):**
  - Requires YAML frontmatter with `name` and `description` (files without frontmatter — such as section-only hunks applied without a base agent template — are ignored). Explicitly set `subagent: true` and `mainAgent: false` for worker subagents.
  - **Frontmatter `model:` vs `invoke_subagent(Model=...)`:** Antigravity's YAML frontmatter `model:` field **only accepts coarse tier enums** (`inherit`, `flash`, or `pro`). Writing a display name like `Gemini Neon (High)` into frontmatter causes Antigravity to drop the agent during discovery. Set `model: pro` (or `inherit`) in YAML frontmatter under `tool_format == "antigravity"`, and instruct `main` in `instructions.md` to pass the exact display name (`{{ model_foundation }}`, `{{ model_strong }}`, `{{ model_inspector }}`, `{{ model_standard }}`, `{{ model_batch }}`) via `invoke_subagent(Model=...)` so Carbon vs Neon tiers remain distinct:
  - `tools` must be a YAML list (`string[]`) of exact Antigravity tool names (`read_file`, `edit_file`, `write_file`, `run_command`, `send_message`). **Never** put a comma-separated Claude Code string (`Read, Grep, Glob`) in Antigravity subagent `tools`: wrong YAML type drops the file and unmapped tool names can hang the subagent.

    | Claude tier (template default) | Antigravity model | Preset variable(s) | Roles |
    | --- | --- | --- | --- |
    | `fable` (`claude-fable-5-2`) | `Gemini Carbon (High)` | `model_foundation` | `foundation-worker` |
    | `opus` (`claude-opus-5-5`) | `Gemini Neon (High)` | `model_strong`, `model_inspector`, `model_batch` | `planner`, `problem-solver`, `inspector`, `art-batch` |
    | `sonnet` (`claude-sonnet-5-5`) | `Gemini Neon (Medium)` | `model_standard` | `standard-worker`, `reviewer`, `librarian`, `release-tester` |

### 2. Claude Code (`claude`)

- **Preset values:** `agent_dir = ".claude"`, `instructions_file = "CLAUDE.md"`, `tool_format = "claude"`, `hooks_file = "settings.json"`.
- **Root instructions:** `CLAUDE.md`.
- **Rules:** `.claude/rules/*.md` (no frontmatter required; optional `paths:` for glob scoping).
- **Skills:** `.claude/skills/<name>/SKILL.md` (`name`, `description` frontmatter).
- **Hooks (`.claude/settings.json`):**
  - Top-level `"hooks"` object with `PreToolUse`, `PostToolUse`, `SessionStart`, etc.
  - Tool matchers: `Edit|Write|MultiEdit|NotebookEdit`, `Bash`, `Read`, `Grep`, `Glob`.
  - Stdin uses snake_case (`tool_input.file_path`, `tool_input.notebook_path`).
  - Blocking: write message to `stderr` and exit with code `2`.
- **Subagents (`.claude/agents/<name>.md`):** YAML frontmatter with `name`, `description`, `model`, `effort`, and comma-separated `tools: Read, Grep, Glob`.

### 3. Other Tools (`gemini`, `chatgpt`, `opencode`, `pi`)

| Preset | `agent_dir` | `instructions_file` | Notes |
| --- | --- | --- | --- |
| `gemini` | `.gemini` | `GEMINI.md` | Legacy Gemini CLI layout (`.gemini/`). Use `antigravity-cli` / `antigravity-app` for Google Antigravity (`.agents/`). |
| `chatgpt` | `.codex` | `AGENTS.md` | OpenAI Codex CLI layout. |
| `opencode` | `.opencode` | `AGENTS.md` | OpenCode layout. |
| `pi` | `.pi` | `AGENTS.md` | Pi coding agent layout. |

---

## Workflow: Adding or Updating a Preset

1. **Create or update `local/presets/<name>.toml`** with `[preset] description` and `[variables]`.
2. **Update affected templates** in `local/templates/<name>/template.toml`:
   - Add default values for any new variable in `[variables]`.
   - Set `render = true` on any fragment that uses `{{ ... }}` or `{% if ... %}`.
   - Use variable-rendered `target` paths (e.g. `target = "{{ agent_dir }}/{{ hooks_file }}"`).
3. **Keep scripts dual-protocol** when possible (auto-detect stdin JSON shape) instead of duplicating scripts per tool.
4. **Verify before committing or releasing:**
   ```sh
   ctxm show <template> -p claude
   ctxm show <template> -p <new-preset>
   ctxm library status
   ```
   Test applying to a scratch directory (`mktemp -d`) with `ctxm -C <dir> apply <template> -p <new-preset> --dry-run` (and actually apply in the temp dir to inspect the rendered JSON/YAML/Markdown and run hook unit tests with sample stdin payloads).
5. **Release changed templates** with `ctxm template release <name> <version>` and push commits + tags together (`git push --follow-tags origin main`).
