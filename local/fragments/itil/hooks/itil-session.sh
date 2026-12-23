#!/usr/bin/env bash
# itil at session start (SessionStart hook for Claude Code and Antigravity):
# prints or injects the project's dashboard into the session's context, or one line saying why it cannot.
# Never fails the session. The database is the main checkout's, also when the session runs in a worktree.
set -u
db="{{ project.path }}/{{ itil_db }}"
input=""
if [ ! -t 0 ]; then
  input="$(cat)"
fi

detect_protocol() {
  if command -v jq >/dev/null 2>&1; then
    if printf '%s' "$input" | jq -e '(.hookEventName? != null) or (.workspacePaths? != null)' >/dev/null 2>&1; then
      printf 'antigravity'
      return
    fi
  elif printf '%s' "$input" | grep -qE '"(hookEventName|workspacePaths)"[[:space:]]*:'; then
    printf 'antigravity'
    return
  fi
  printf 'claude'
}

proto="$(detect_protocol)"

emit_msg() {
  local msg="$1"
  if [ "$proto" = "antigravity" ]; then
    if command -v jq >/dev/null 2>&1; then
      jq -n --arg msg "$msg" '{injectSteps: [{systemMessage: {systemMessage: $msg}}]}'
    else
      printf '{}\n'
    fi
  else
    printf '%s\n' "$msg"
  fi
  exit 0
}

if ! command -v itil >/dev/null 2>&1; then
  emit_msg "itil is not on PATH: work records cannot be read (see the itil skill, Setup)."
fi
if [ ! -f "$db" ]; then
  emit_msg "itil: no database at $db yet; it is created with 'itil db init' (see the itil skill, Setup)."
fi
out="$(itil --db "$db" status 2>&1 | head -n 120 || printf 'itil status failed; say so.')"
emit_msg "$(printf 'itil dashboard (%s):\n%s' "$db" "$out")"
