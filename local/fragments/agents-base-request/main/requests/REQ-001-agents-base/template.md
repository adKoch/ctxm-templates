# REQ-001 template

## Sources
Written in `ai-directives/templates/agents-base/`, laid out as in a project, imported with
`ctxm template new agents-base` and `ctxm template add agents-base templates/agents-base --render`.

## Contents
| Target | Merge type | What |
|---|---|---|
| `CLAUDE.md` | `markdown-merge` | main's section: roles, when to call each, the flow |
| `.claude/agents/<role>.md` | `markdown-merge` | the seven role files, model from the tier variables |
| `main/planner-guide.md` | `markdown-merge` | the planner guide (`flow.md`) |
| `main/discussions/`, `main/requests/`, `main/plans/` | | main's library |
| `.claude/settings.json` | `json-merge` | hooks: inspector runs nothing; reviewer writes only the manifest and its report |
| `tests/tags.toml`, `scripts/test-history.sh` | `skip-if-exists`, `replace` | the tag manifest and the history query |

## Variables
`model_foundation`, `model_standard`, `model_strong`.

## Trial
`ctxm apply --dry-run` against an existing project (sling-defender, or a copy) shows how it merges with that
project's own `CLAUDE.md` and agents before anything is written.
