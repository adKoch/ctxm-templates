## Guardrails (itil)
- Guardrails and misfits live in `itil` as `guardrail` (`GRD-n`) and `misfit` (`MIS-n`) records, installed once from
  `{{ agent_dir }}/skills/guardrails-itil/guardrails-pack.toml` (`itil pack import`). Full procedure: the
  `guardrails-itil` skill.
- **Scopes enforce the audit boundary:** enable built-in `scope` (`itil builtin set scope on`) and assign every
  `guardrail` and `misfit` to its domain scope (e.g., `performance`, `security`, `ux`, `workflow`).
- **Role split (main writes, agents calibrate, two-role check):** only `main` creates/moves `itil` records; workers
  never create, edit, loosen, or retire `GRD`s (they only flag suspected broken metrics in their report).
  - **Propose:** `planner` at release planning (only for *new* domains/risk surfaces) or `problem-solver` from a `MIS`.
  - **Verify:** `inspector` or `reviewer` (never the role whose task is blocked) confirms the measurement ran to a real
    baseline and thresholds are grounded before `main` moves `GRD` to `active` (or recalibrates/retires it).
  - **Measure:** `inspector` (milestone check) and `release-tester` (final test / benchmarks) report values; `main`
    updates `current_value` and `zone` (`safe`, `warning`, `breached`) in one `itil record set` call.
  - **Owner escalation:** plain-language product trade-offs only—never ask the owner to approve raw threshold numbers.
- **Release checkpoints (`REL-n`):**
  - `planned`: `planner` checks `guardrails_warning` + `misfits_open` in touched scopes and proposes `GRD`s only for
    newly introduced domains (skip on `smallfix`-only patch releases unless a bug was a misfit).
  - `built` → `tested`: `guardrails_breached` and `guardrails_needs_audit` must be clear for touched scopes.
  - `deployed` → `closed`: include a short plain-language guardrails summary in the RC record (`ctxm/releases/`) and
    move any `GRD` that stayed `unmeasured` all release to `needs_audit` for fixing or retirement.
- **Metric incidents:**
  - *Real regression (valid breach):* `INC` linked `affects GRD-n`; fix the product, not the threshold.
  - *Broken/flaky/nonsensical metric:* `INC` tagged `metric-incident` linked `affects GRD-n` + **quarantine** `GRD-n`
    in `needs_audit` until `problem-solver` fixes/recalibrates/retires it and `inspector`/`reviewer` verifies.
  - *Blind spot (failure while guardrails are `safe`):* log `MIS`, encode a `GRD` (or dismiss with rationale), and
    audit all other `active` `GRD`s in the same scope (`needs_audit`).
  - *Conflict / paralysis:* move conflicting `GRD`s to `needs_audit` + `INC` (`metric-incident`); resolve agent-side or
    escalate genuine product trade-offs to the owner in plain language.
- **History is the audit log:** threshold changes and retirements stay in `itil record history <GRD key>` with evidence
  and verifying role in `rationale`; never silently loosen thresholds or delete records.
