#!/usr/bin/env bash
# itil at session start (Claude Code SessionStart hook): prints the project's dashboard into the session's context,
# or one line saying why it cannot. Never fails the session.
set -u
project="${CLAUDE_PROJECT_DIR:-$PWD}"
db="$project/{{ itil_db }}"

if ! command -v itil >/dev/null 2>&1; then
  echo "itil is not on PATH: work records cannot be read (see the itil skill, Setup)."
  exit 0
fi
if [ ! -f "$db" ]; then
  echo "itil: no database at {{ itil_db }} yet; main creates it with 'itil --db {{ itil_db }} db init'."
  exit 0
fi
echo "itil dashboard ({{ itil_db }}):"
itil --db "$db" status 2>&1 | head -n 120 || echo "itil status failed; tell main."
exit 0
