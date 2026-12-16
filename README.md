# ctxm-templates

A public [`ctxm`](https://github.com/adKoch/ctxm) template library of composable AI-assisted engineering workflows, coding rules, ITIL work-tracking layers, and tool presets. Built for developers using `ctxm` — or anyone exploring how to structure reusable agent instructions, skills, hooks, and rules across tools like Claude Code, Gemini/Antigravity, Codex/ChatGPT, OpenCode, and Pi.

Part of a three-repo workflow set: [`ctxm`](https://github.com/adKoch/ctxm) (template manager CLI & Web UI) · **`ctxm-templates`** (this library) · [`itil-mngr`](https://github.com/adKoch/itil-mngr) (local ITSM CLI used by the `*-itil` templates).

## Quickstart

Requires [`ctxm`](https://github.com/adKoch/ctxm#install) (`>= 0.9.0`):

```sh
git clone https://github.com/adKoch/ctxm-templates.git
export CTXM_LIBRARY="$PWD/ctxm-templates"

# List all templates and check library health
ctxm templates
ctxm library status

# Inspect what a template applies with a tool preset
ctxm show public-repo -p claude
ctxm show public-repo -p gemini

# Apply one or more presets into a project (dry run first)
mkdir -p /tmp/demo-project
ctxm -C /tmp/demo-project apply public-repo -p claude --dry-run
ctxm -C /tmp/demo-project apply public-repo -p gemini --dry-run
```

To make this checkout your default library permanently:

```sh
ctxm config library "$PWD/ctxm-templates"
```

This repository dogfoods `ctxm` on itself with both the `gemini` and `claude` presets side by side (`GEMINI.md`, `CLAUDE.md`, `.gemini/`, `.claude/`).

## What is in this library

Templates use `ctxm` format 2: tool-specific paths (`agent_dir`, `instructions_file`) and model tiers are variables filled by composable presets in `local/presets/` (`claude`, `gemini`, `chatgpt`, `opencode`, `pi`, `deepseek`), so the same workflow applies cleanly to different AI coding tools — or several side by side in one repo.

### How the 3 repos work together

```mermaid
flowchart LR
  subgraph Lib["ctxm-templates (this library)"]
    T["Templates & fragments\n(ctxm, itil, agents-base, coding,\nrust, cli, web-ui, public-repo, ...)"]
    P["Presets\n(claude, gemini, chatgpt,\nopencode, pi, deepseek)"]
  end

  CTXM["ctxm CLI & Web UI\n(format-aware 3-way merge)"]
  ITIL["itil-mngr CLI\n(local SQLite work & reservations)"]

  subgraph Repo["Your Project Repository"]
    OUT["CLAUDE.md / GEMINI.md / AGENTS.md\n.claude/ / .gemini/ / .codex/\nrules, skills, hooks, agents"]
    DB["Local itil DB\n(requests, tasks, defects, reservations)"]
  end

  T --> CTXM
  P --> CTXM
  CTXM -->|"ctxm apply / update"| OUT
  ITIL -->|"itil status / reserve"| DB
  OUT -. "*-itil templates" .-> ITIL
```

1. **[`ctxm`](https://github.com/adKoch/ctxm)** renders and 3-way merges templates + presets from this library into any project repository while keeping project-specific rules in an isolated `.ctxm/own/` layer.
2. **`ctxm-templates`** (this repo) holds the reusable building blocks — engineering rules, multi-agent roles, public-repo hygiene, and ITIL process layers.
3. **[`itil-mngr`](https://github.com/adKoch/itil-mngr)** backs the `*-itil` templates with a local SQLite database for structured work records (requests, tasks, defects, releases) and shared-resource reservations across concurrent agent sessions.

### Template families

- **Core & agent workflows** (`ctxm`, `agents-base`, `agents-metawork`, `release-planning`, `guardrails`) — managed-file guard hooks, multi-role agent teams (planner, workers, inspector, reviewer, problem-solver, librarian), release planning, and engineering guardrails.
- **Engineering rules** (`coding`, `rust`, `cli`, `multi-component`, `network-security`, `nix`, `web-ui`) — language-agnostic clean code, Rust, CLI contracts, multi-component architecture, loopback/network security, Nix flakes, and browser UIs.
- **ITIL work-tracking layers** (`itil`, `agents-itil`, `release-itil`, `guardrails-itil`, `multi-component-itil`, `network-security-itil`, `web-ui-itil`, `godot-itil`, `godot-csharp-itil`, `game-itil`, `game-itil-csharp`) — pairs agent workflows and shared-resource reservations with [`itil-mngr`](https://github.com/adKoch/itil-mngr).
- **Game & art workflows** (`godot`, `godot-csharp`, `game-code`, `game-code-csharp`, `art-studio`, `art-godot-delivery`) — Godot 4 (GDScript and C#/.NET), feel/play-session loops, and 3D art delivery.
- **Public presence** (`public-repo`, `public-repo-github`) — auditable signals, security hygiene, stranger-test checks, and parameterized GitHub community/reporting files (`SECURITY.md`, `CONTRIBUTING.md`, issue/PR templates).

Run `ctxm templates` for the live list and `ctxm show <template>` for each template's entries, links, and released versions.

## Repository layout

- `local/templates/<name>/template.toml` — format-2 template manifests and versioned links.
- `local/fragments/<group>/` — reusable Markdown, TOML, JSON, and script fragments.
- `local/presets/<name>.toml` — composable variable presets for tools and model tiers.

## Discussions, issues, and contributing

- **Discuss workflows & ideas:** [GitHub Discussions](https://github.com/adKoch/ctxm-templates/discussions) — share how you structure AI workflows, ask questions, or propose new template patterns.
- **Report a bug or broken template:** [GitHub Issues](https://github.com/adKoch/ctxm-templates/issues).
- **Report a security issue:** see [SECURITY.md](SECURITY.md) (private [GitHub Security Advisories](https://github.com/adKoch/ctxm-templates/security/advisories/new)).
- **Contribute:** see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Licensed under the [Apache License, Version 2.0](LICENSE).
