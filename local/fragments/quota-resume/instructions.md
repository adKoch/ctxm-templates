## Quota & Auto-Resume
- Check live account quota on demand with `agy usage --json` (returns each bucket's `remaining_fraction` and UTC `reset_time`).
- A debounced `PreInvocation` hook (`{{ agent_dir }}/hooks/quota-resume.sh`) polls `agy usage --json` at most every {{ quota_poll_seconds }}s and injects a warning when any bucket drops to or below {{ quota_warn_fraction }} remaining.
- **When warned of low quota:**
  1. Finish only the current atomic edit/check; do not start a new multi-step phase.
  2. Write a concise checkpoint to `ctxm/tmp/quota-checkpoint.md` (completed work, exact next step, key files, and verification command).
  3. If the reset wait is within {{ quota_max_auto_wait_hours }} hours (for example a 5-hour window), schedule a one-shot resume in the current thread via T3 Code's `schedule_task` (`schedule: { type: "once", runAt: "<suggested resume_at>" }`, `bindToCurrentThread: true`, prompt pointing at `ctxm/tmp/quota-checkpoint.md`), then end the turn. For longer waits (such as multi-day weekly resets), report the reset time to the owner and ask before scheduling.
- **When woken by a scheduled resume:** read `ctxm/tmp/quota-checkpoint.md`, remove it once absorbed, and continue the task.
- A `Stop` hook fallback runs only if a turn terminates with `ERROR` at 0% quota and the reset is within {{ quota_max_auto_wait_hours }} hours, scheduling one resume per `(conversationId, reset_time)` to avoid loops.
