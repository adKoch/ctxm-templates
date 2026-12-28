#!/usr/bin/env bash
# ctxm guard for Claude Code and Antigravity hooks.
#   pre:  refuses an edit to a ctxm-managed file (conflicted files may be edited to settle them).
#   post: reports managed files that changed and a broken ctxm state, once per new finding.
set -u
mode="${1:-}"
input="$(cat)"

detect_protocol() {
  if command -v jq >/dev/null 2>&1; then
    if printf '%s' "$input" | jq -e '(.hookEventName? != null) or (.toolCall? != null)' >/dev/null 2>&1; then
      printf 'antigravity'
      return
    fi
  elif printf '%s' "$input" | grep -qE '"(hookEventName|toolCall)"[[:space:]]*:'; then
    printf 'antigravity'
    return
  fi
  printf 'claude'
}

proto="$(detect_protocol)"

resolve_project() {
  if [ -n "${CLAUDE_PROJECT_DIR:-}" ]; then
    printf '%s' "$CLAUDE_PROJECT_DIR"
    return
  fi
  if [ -n "${GEMINI_PROJECT_DIR:-}" ]; then
    printf '%s' "$GEMINI_PROJECT_DIR"
    return
  fi
  if [ "$proto" = "antigravity" ] && command -v jq >/dev/null 2>&1; then
    local cwd_p ws_p
    cwd_p="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null || true)"
    ws_p="$(printf '%s' "$input" | jq -r '.workspacePaths[0] // empty' 2>/dev/null || true)"
    if [ -n "$cwd_p" ] && [ -d "$cwd_p/.ctxm" ]; then
      printf '%s' "$cwd_p"
      return
    fi
    if [ -n "$ws_p" ] && [ -d "$ws_p/.ctxm" ]; then
      printf '%s' "$ws_p"
      return
    fi
    if [ -n "${cwd_p:-$ws_p}" ]; then
      printf '%s' "${cwd_p:-$ws_p}"
      return
    fi
  fi
  case "$PWD" in
    */.agents|*/.agent|*/.claude|*/.gemini)
      (cd .. && pwd)
      ;;
    *)
      printf '%s' "$PWD"
      ;;
  esac
}

project="$(resolve_project)"
state_file="$project/ctxm/tmp/.ctxm-guard"

emit_allow() {
  if [ "$proto" = "antigravity" ]; then
    printf '{}\n'
  fi
  exit 0
}

emit_deny() {
  local msg="$1"
  if [ "$proto" = "antigravity" ]; then
    if command -v jq >/dev/null 2>&1; then
      jq -nc --arg reason "$msg" '{decision: "deny", reason: $reason}'
    else
      local escaped
      escaped="$(printf '%s' "$msg" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr '\n' ' ')"
      printf '{"decision":"deny","reason":"%s"}\n' "$escaped"
    fi
    exit 0
  fi
  printf '%s\n' "$msg" >&2
  exit 2
}

emit_notice() {
  local msg="$1"
  if [ "$proto" = "antigravity" ]; then
    if command -v jq >/dev/null 2>&1; then
      jq -nc --arg msg "$msg" '{injectSteps: [{systemMessage: {systemMessage: $msg}}]}'
    else
      local escaped
      escaped="$(printf '%s' "$msg" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr '\n' ' ')"
      printf '{"injectSteps":[{"systemMessage":{"systemMessage":"%s"}}]}\n' "$escaped"
    fi
    exit 0
  fi
  printf '%s\n' "$msg" >&2
  exit 2
}

managed_states() {
  [ -d "$project/.ctxm" ] || return 3
  command -v ctxm >/dev/null 2>&1 || { echo "ctxm is not on PATH, so managed files cannot be checked"; return 4; }
  ctxm -C "$project" status --porcelain 2>&1
}

# Names the writers of porcelain status lines (fields 4 and on); "." is the project's own layer.
writers_awk='function writers(   w, i) { w = ""; for (i = 4; i <= NF; i++) w = w (w == "" ? "" : ", ") ($i == "." ? "the project'"'"'s own" : $i); return w }'

edited_path() {
  local path=""
  if command -v jq >/dev/null 2>&1; then
    if [ "$proto" = "antigravity" ]; then
      path="$(printf '%s' "$input" | jq -r '.toolCall.args.Path // .toolCall.args.path // empty' 2>/dev/null || true)"
    else
      path="$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' 2>/dev/null || true)"
    fi
  else
    if [ "$proto" = "antigravity" ]; then
      path="$(printf '%s' "$input" | sed -n 's/.*"\(Path\|path\)"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\2/p' | head -n1)"
    else
      path="$(printf '%s' "$input" | sed -n 's/.*"\(file_path\|notebook_path\)"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\2/p' | head -n1)"
    fi
  fi
  case "$path" in "$project"/*) path="${path#"$project"/}" ;; esac
  printf '%s' "$path"
}

guard_edit() {
  local path status line writers_str
  path="$(edited_path)"
  [ -n "$path" ] || emit_allow
  case "$path" in .ctxm/*)
    emit_deny "ctxm guard: .ctxm/ is ctxm's own state; never edit it." ;;
  esac
  status="$(managed_states)" || emit_allow
  line="$(printf '%s\n' "$status" | awk -F '\t' -v p="$path" '$1 == "file" && $2 == p')"
  [ -n "$line" ] || emit_allow
  case "$(printf '%s' "$line" | cut -f3)" in
    conflicted) emit_allow ;;
  esac
  writers_str="$(printf '%s\n' "$line" | awk -F '\t' "$writers_awk { print writers() }")"
  emit_deny "ctxm guard: $path is managed by ctxm (written by $writers_str) and read-only. A change to a template's part goes to that template; a change to the project's own part goes into a draft. Describe it to main. See the ctxm skill."
}

report_changes() {
  local status rc findings
  status="$(managed_states)"; rc=$?
  [ "$rc" -eq 3 ] && emit_allow
  if [ "$rc" -eq 4 ]; then
    findings="$status"
  elif [ "$rc" -ne 0 ]; then
    findings="ctxm status failed (exit $rc): $status"
  else
    findings="$(printf '%s\n' "$status" | awk -F '\t' "$writers_awk"'
      $1 == "file" && ($3 == "modified" || $3 == "missing" || $3 == "unreadable") { print "  " $3 ": " $2 " (" writers() ")" }')"
  fi
  if [ -z "$findings" ]; then rm -f "$state_file"; emit_allow; fi
  if [ -f "$state_file" ] && [ "$(cat "$state_file")" = "$findings" ]; then emit_allow; fi
  mkdir -p "$(dirname "$state_file")" && printf '%s' "$findings" > "$state_file"
  emit_notice "$(printf 'ctxm guard: the ctxm setup changed. Stop and restore it before going on (see the ctxm skill):\n%s' "$findings")"
}

case "$mode" in
  pre) guard_edit ;;
  post) report_changes ;;
  *) echo "usage: ctxm-guard.sh pre|post" >&2; exit 1 ;;
esac
