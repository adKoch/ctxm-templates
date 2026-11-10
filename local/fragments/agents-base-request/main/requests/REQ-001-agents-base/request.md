---
id: REQ-001
title: agents-base, the shared agent roster as a ctxm template
status: draft          # draft → approved (by the owner only)
approved_by:
source: main/discussions/2026-11-10-agent-templates.md
---
# REQ-001 agents-base

## Goal
A ctxm template that gives any project a main session, a planner and six subagents with fixed jobs, so the owner
approves a request set and the implementation then runs hands-off: fast in wall-clock time, readable code, few tests.
Domain templates (`game-code`, `game-art`) link this one and add their sections; they are separate requests.

## The set
| File | What it fixes |
|---|---|
| `roles.md` | each role: model tier, what it may run and write, its input and output |
| `flow.md` | request → plan → stages → verification groups; fixes, exceptions, round limits |
| `testing.md` | tags, dormant tests, failure history, test-tampering checks |
| `template.md` | what the ctxm template contains and how it is applied |

## Acceptance
- Given an empty project, when `ctxm apply agents-base` runs with the model variables, then the project has main's
  section in `CLAUDE.md`, the seven role files, the planner guide, main's library folders and the hooks.
- Given a project with its own `CLAUDE.md` and agents, when `--dry-run` runs, then its own sections stay and the
  base sections are added beside them.
- Given a role file, when the owner reads it, then it names no project, domain or model, only a tier.
- Given the inspector, when it tries to run a command, then a hook refuses it.
- Given the reviewer, when it tries to write anything but the test manifest and its report, then a hook refuses it.

## Out of scope
- Godot, the scenario runner, art (domain templates).
- The librarian, wiki and records layout: `agents-metawork`, a later request.
- A Codex variant (no Fable there); only the tier variables keep it possible.
- Changing ctxm itself. Gaps found while dogfooding go to ctxm's own records.
