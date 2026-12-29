#!/usr/bin/env bash
# Antigravity quota-resume hook for ctxm projects.
#
#   quota-resume.sh pre   — PreInvocation: debounced poll of `agy usage --json`;
#                           injects a systemMessage when remaining quota drops
#                           to or below WARN_FRACTION so the agent can checkpoint
#                           and schedule a resume past reset_time.
#   quota-resume.sh stop  — Stop: fallback when a turn terminates with ERROR at
#                           0% quota; schedules one resume per (conversationId,
#                           reset_time) if the wait is within MAX_AUTO_WAIT_HOURS.
#
# Test/override env vars (all optional):
#   QUOTA_RESUME_USAGE_CMD     Command returning `agy usage --json` output.
#   QUOTA_RESUME_NOW_EPOCH     Override current UTC epoch seconds.
#   QUOTA_RESUME_SCHEDULE_CMD  Command receiving schedule_task JSON on stdin
#                              (replaces T3 Code ACP MCP call during tests).
set -euo pipefail

mode="${1:-}"
payload=$(cat || true)

WARN_FRACTION="{{ quota_warn_fraction }}"
POLL_SECONDS="{{ quota_poll_seconds }}"
BUFFER_SECONDS="{{ quota_resume_buffer_seconds }}"
MAX_AUTO_WAIT_SECONDS=$(( {{ quota_max_auto_wait_hours }} * 3600 ))

# Dependencies: fail open cleanly if jq is unavailable.
if ! command -v jq >/dev/null 2>&1; then
  echo '{}'
  exit 0
fi

# Resolve project root (mirrors ctxm-guard.sh worktree-safe resolution).
resolve_project() {
  local cwd_p ws_p
  cwd_p=$(printf '%s' "$payload" | jq -r '.cwd // empty' 2>/dev/null || true)
  if [ -n "$cwd_p" ] && [ -d "$cwd_p/.ctxm" ]; then
    printf '%s' "$cwd_p"
    return 0
  fi
  ws_p=$(printf '%s' "$payload" | jq -r '.workspacePaths[0] // empty' 2>/dev/null || true)
  if [ -n "$ws_p" ] && [ -d "$ws_p/.ctxm" ]; then
    printf '%s' "$ws_p"
    return 0
  fi
  local dir="${cwd_p:-${ws_p:-$PWD}}"
  while [ "$dir" != "/" ] && [ -n "$dir" ]; do
    if [ -d "$dir/.ctxm" ]; then
      printf '%s' "$dir"
      return 0
    fi
    dir=$(dirname "$dir")
  done
  return 1
}

project=$(resolve_project) || { echo '{}'; exit 0; }
state_dir="$project/ctxm/tmp"
state_file="$state_dir/.quota-resume-state.json"
mkdir -p "$state_dir"

now_epoch="${QUOTA_RESUME_NOW_EPOCH:-$(date -u +%s)}"
conv_id=$(printf '%s' "$payload" | jq -r '.conversationId // "default"' 2>/dev/null || printf 'default')

# Ensure state file is valid JSON.
if [ ! -f "$state_file" ] || ! jq -e 'type == "object"' "$state_file" >/dev/null 2>&1; then
  printf '{}' > "$state_file"
fi

fetch_usage() {
  if [ -n "${QUOTA_RESUME_USAGE_CMD:-}" ]; then
    eval "$QUOTA_RESUME_USAGE_CMD" 2>/dev/null || return 1
  elif command -v agy >/dev/null 2>&1; then
    agy usage --json 2>/dev/null || return 1
  else
    return 1
  fi
}

# Extract the lowest-remaining bucket from `agy usage --json` output.
# Returns JSON object: {id, name, window, remaining_fraction, reset_time,
# reset_epoch, wait_seconds, resume_at} or null if no buckets exist.
extract_most_urgent_bucket() {
  local usage_json="$1"
  printf '%s' "$usage_json" | jq -c \
    --argjson now "$now_epoch" \
    --argjson buf "$BUFFER_SECONDS" '
    [
      (.command.data.groups // [])[]
      | (.buckets // [])[]
      | select(.remaining_fraction != null and .reset_time != null)
      | . as $b
      | ($b.reset_time | fromdateiso8601) as $re
      | {
          id: ($b.id // "unknown"),
          name: ($b.name // $b.id // "Quota"),
          window: ($b.window // "unknown"),
          remaining_fraction: $b.remaining_fraction,
          reset_time: $b.reset_time,
          reset_epoch: $re,
          wait_seconds: ($re - $now),
          resume_at: (($re + $buf) | todateiso8601)
        }
    ]
    | sort_by(.remaining_fraction)
    | first // empty
  ' 2>/dev/null || true
}

update_state() {
  local filter="$1"
  shift
  local tmp="${state_file}.tmp.$$"
  if jq "$@" "$filter" "$state_file" > "$tmp" 2>/dev/null; then
    mv -f "$tmp" "$state_file"
  else
    rm -f "$tmp"
  fi
}

case "$mode" in
  pre)
    last_poll=$(jq -r --arg c "$conv_id" '.[$c].last_poll_epoch // 0' "$state_file" 2>/dev/null || printf '0')
    inv_num=$(printf '%s' "$payload" | jq -r '.invocationNum // 0' 2>/dev/null || printf '0')
    elapsed=$(( now_epoch - last_poll ))

    # Debounce: skip polling if we checked recently.
    if [ "$last_poll" -gt 0 ] && [ "$elapsed" -lt "$POLL_SECONDS" ]; then
      echo '{}'
      exit 0
    fi

    usage_json=$(fetch_usage) || { echo '{}'; exit 0; }
    bucket=$(extract_most_urgent_bucket "$usage_json")
    if [ -z "$bucket" ]; then
      echo '{}'
      exit 0
    fi

    update_state '.[$c] = ((.[$c] // {}) + {last_poll_epoch: $now})' \
      --arg c "$conv_id" --argjson now "$now_epoch"

    is_low=$(printf '%s' "$bucket" | jq -r --argjson warn "$WARN_FRACTION" \
      'if .remaining_fraction <= $warn then "yes" else "no" end')

    b_id=$(printf '%s' "$bucket" | jq -r '.id')
    b_name=$(printf '%s' "$bucket" | jq -r '.name')
    b_window=$(printf '%s' "$bucket" | jq -r '.window')
    b_pct=$(printf '%s' "$bucket" | jq -r '((.remaining_fraction * 1000) | round / 10)')
    b_reset=$(printf '%s' "$bucket" | jq -r '.reset_time')
    b_wait=$(printf '%s' "$bucket" | jq -r '.wait_seconds')
    b_resume=$(printf '%s' "$bucket" | jq -r '.resume_at')
    warn_key="${b_id}@${b_reset}"

    if [ "$is_low" != "yes" ]; then
      # Quota healthy: clear any previous warning key so a future drop warns again.
      update_state '.[$c] = ((.[$c] // {}) | del(.warned_key))' --arg c "$conv_id"
      echo '{}'
      exit 0
    fi

    prev_warn=$(jq -r --arg c "$conv_id" '.[$c].warned_key // empty' "$state_file" 2>/dev/null || true)
    if [ "$prev_warn" = "$warn_key" ]; then
      echo '{}'
      exit 0
    fi

    update_state '.[$c] = ((.[$c] // {}) + {warned_key: $wk})' \
      --arg c "$conv_id" --arg wk "$warn_key"

    if [ "$b_wait" -gt 0 ] && [ "$b_wait" -le "$MAX_AUTO_WAIT_SECONDS" ]; then
      action_hint="Reset is within {{ quota_max_auto_wait_hours }}h. Finish only the current atomic step, write a concise checkpoint to ctxm/tmp/quota-checkpoint.md, call schedule_task with schedule={type:\"once\", runAt:\"${b_resume}\"} and bindToCurrentThread=true to resume from that checkpoint, then end this turn."
    else
      action_hint="Reset is more than {{ quota_max_auto_wait_hours }}h away (likely a weekly window). Finish the current atomic step, write a checkpoint to ctxm/tmp/quota-checkpoint.md, and ask the owner before scheduling a resume for ${b_resume}."
    fi

    msg="Quota warning (quota-resume hook): ${b_name} (${b_window}) is at ${b_pct}% remaining (resets at ${b_reset}, suggested resume_at ${b_resume}). ${action_hint}"
    jq -cn --arg m "$msg" '{injectSteps: [{systemMessage: {systemMessage: $m}}]}'
    ;;

  stop)
    term_reason=$(printf '%s' "$payload" | jq -r '.terminationReason // empty' 2>/dev/null || true)
    if [ "$term_reason" != "ERROR" ]; then
      echo '{}'
      exit 0
    fi

    usage_json=$(fetch_usage) || { echo '{}'; exit 0; }
    bucket=$(extract_most_urgent_bucket "$usage_json")
    if [ -z "$bucket" ]; then
      echo '{}'
      exit 0
    fi

    is_exhausted=$(printf '%s' "$bucket" | jq -r \
      'if .remaining_fraction <= 0.001 then "yes" else "no" end')
    b_id=$(printf '%s' "$bucket" | jq -r '.id')
    b_name=$(printf '%s' "$bucket" | jq -r '.name')
    b_reset=$(printf '%s' "$bucket" | jq -r '.reset_time')
    b_wait=$(printf '%s' "$bucket" | jq -r '.wait_seconds')
    b_resume=$(printf '%s' "$bucket" | jq -r '.resume_at')
    sched_key="${b_id}@${b_reset}"

    if [ "$is_exhausted" != "yes" ]; then
      echo '{}'
      exit 0
    fi

    if [ "$b_wait" -le 0 ] || [ "$b_wait" -gt "$MAX_AUTO_WAIT_SECONDS" ]; then
      echo '{}'
      exit 0
    fi

    prev_sched=$(jq -r --arg c "$conv_id" '.[$c].scheduled_key // empty' "$state_file" 2>/dev/null || true)
    if [ "$prev_sched" = "$sched_key" ]; then
      echo '{}'
      exit 0
    fi

    checkpoint_note="Check ctxm/tmp/quota-checkpoint.md if present, otherwise inspect recent changes and continue the interrupted task."
    resume_prompt="Auto-resume after ${b_name} quota reset (${b_reset}). ${checkpoint_note}"
    sched_payload=$(jq -cn \
      --arg title "Auto-resume after quota reset" \
      --arg runAt "$b_resume" \
      --arg prompt "$resume_prompt" \
      '{
        title: $title,
        bindToCurrentThread: true,
        schedule: { type: "once", runAt: $runAt },
        prompt: $prompt
      }')

    scheduled="no"
    if [ -n "${QUOTA_RESUME_SCHEDULE_CMD:-}" ]; then
      if printf '%s' "$sched_payload" | eval "$QUOTA_RESUME_SCHEDULE_CMD" >/dev/null 2>&1; then
        scheduled="yes"
      fi
    elif [ -n "${T3_ACP_MCP_NODE:-}" ]; then
      if ELECTRON_RUN_AS_NODE=1 "$T3_ACP_MCP_NODE" ${T3_ACP_MCP_ENTRYPOINT:+"$T3_ACP_MCP_ENTRYPOINT"} \
        acp-mcp-call schedule_task "$sched_payload" >/dev/null 2>&1; then
        scheduled="yes"
      fi
    else
      printf '%s\t%s\t%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$conv_id" "$b_resume" \
        >> "$state_dir/quota-resume.log"
      scheduled="logged"
    fi

    if [ "$scheduled" != "no" ]; then
      update_state '.[$c] = ((.[$c] // {}) + {scheduled_key: $sk, last_scheduled_at: $ra})' \
        --arg c "$conv_id" --arg sk "$sched_key" --arg ra "$b_resume"
    fi

    # Never force continuation at 0% quota; allow the turn to stop cleanly.
    echo '{}'
    ;;

  *)
    echo '{}'
    ;;
esac
