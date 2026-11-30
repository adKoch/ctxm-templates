#!/usr/bin/env bash
# itil at session start (Claude Code SessionStart hook): prints the project's dashboard into the session's context,
# or one line saying why it cannot. Never fails the session. The database is the main checkout's, also when the
# session runs in a worktree.
set -u
db="{{ project.path }}/{{ itil_db }}"

if ! command -v itil >/dev/null 2>&1; then
  echo "itil is not on PATH: work records cannot be read (see the itil skill, Setup)."
  exit 0
fi
if [ ! -f "$db" ]; then
  echo "itil: no database at $db yet; it is created with 'itil db init' (see the itil skill, Setup)."
  exit 0
fi
echo "itil dashboard ($db):"
itil --db "$db" status 2>&1 | head -n 120 || echo "itil status failed; say so."
exit 0
