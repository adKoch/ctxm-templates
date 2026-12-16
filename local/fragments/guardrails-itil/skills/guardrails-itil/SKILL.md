---
name: guardrails-itil
description: How to enforce the constraint-driven negative-metrics (guardrails) method using the itil CLI - importing the guardrails pack, managing GRD and MIS records, assigning scopes, updating measurements and safe/warning/breached zones, running the mandatory scope audit loop when a new guardrail is discovered, and checking breach gates before completing work. Use alongside the itil and guardrails skills whenever guardrails or misfits are created, measured, audited, or checked as a gate.
---
# Enforcing Guardrails with `itil`

This maps the `guardrails` rules (`{{ agent_dir }}/rules/guardrails.md`) onto `itil` records, scopes, links, and saved
views. Run `itil` with `--json` when a script or agent consumes the output.

## 1. One-time setup
After `itil db init`, import the guardrails pack and turn on scopes:
```sh
itil pack import {{ agent_dir }}/skills/guardrails-itil/guardrails-pack.toml
itil builtin set scope on
```
Register domain scopes as the project expands (e.g., `itil scope add performance --name Performance`,
`itil scope add cost --name Cost`, `itil scope add ux --name UX`). The pack adds:
- Trait `guardrail_bounds`: `violation_when` (`above` | `below`), `red_line`, `safety_margin`, `current_value`, `unit`,
  `zone` (`unmeasured` | `safe` | `warning` | `breached`).
- Types: `guardrail` (`GRD-n`) and `misfit` (`MIS-n`).
- Views: `guardrails_breached`, `guardrails_warning`, `guardrails_needs_audit`, `misfits_open` (shown automatically in
  `itil status`).

## 2. Gate check (before completing or shipping work)
Check for breached guardrails and pending audits:
```sh
itil record list --view guardrails_breached --json
itil record list --view guardrails_needs_audit --json
```
- **Any record in `guardrails_breached`** (in a touched scope): hard gate—remediate before marking work done or
  shipping.
- **Records in `guardrails_warning`**: drift alert—widen the margin before taking on more risk in that scope.
- **Records in `safe`**: satisficed—stop optimizing and focus on stakeholder intent.

## 3. Recording a measurement (two-zone rule)
Because `itil` does not yet compute field-to-field threshold comparisons natively, compute `zone` from `violation_when`,
`red_line`, and `safety_margin`, and write both fields atomically:
- If `violation_when = above`:
  - `current_value > red_line` → `breached`
  - `current_value > safety_margin` → `warning`
  - otherwise → `safe`
- If `violation_when = below`:
  - `current_value < red_line` → `breached`
  - `current_value < safety_margin` → `warning`
  - otherwise → `safe`

```sh
itil record set GRD-1 --set current_value=420 --set zone=warning
```
Every update is preserved in `itil record history GRD-1`.

## 4. Discovering a misfit
When an outcome is unacceptable despite all existing guardrails being `safe`:
```sh
itil record create misfit \
  --title "Checkout stalls on slow mobile networks" \
  --scope performance \
  --set observed_behavior="P95 checkout latency hit 4.8s on 3G while mean stayed under 300ms" \
  --set expected_boundary="P95 checkout latency must stay below 2000ms"
```
Link the work or change that revealed it: `itil link add MIS-1 caused_by CHG-4` (or `TSK-12`).
- If the owner dismisses it as a one-off: `itil record set MIS-1 --set disposition_notes="..."` then
  `itil record move MIS-1 dismissed`.

## 5. Encoding a guardrail & running the mandatory scope audit
1. Create the guardrail in `proposed` state and link it to the misfit (or `REL-n` when proposed at release planning):
   ```sh
   itil record create guardrail \
     --title "Checkout P95 latency" \
     --scope performance \
     --set violation_when=above \
     --set red_line=2000 \
     --set safety_margin=1500 \
     --set unit=ms \
     --set zone=unmeasured \
     --set measurement="Run checkout load script; read P95 in ms" \
     --set rationale="Prevents mobile checkout abandonment (MIS-1); baseline 1180ms; verified by inspector"
   itil link add GRD-2 resolves MIS-1
   itil record move MIS-1 encoded
   ```
2. **Baseline & two-role verify before activation:** run the measurement command at least once to record a real
   `current_value` + `zone`, and have an independent checker role (`inspector` or `reviewer`, never the blocked worker)
   verify that the measurement reflects the failure mode and the thresholds are grounded in the baseline or a hard
   system limit.
3. **Flag related guardrails for audit:** list every other `active` guardrail in the same scope (`itil record related
   GRD-2 --json` or `itil record list --type guardrail --state active --where 'scope=performance' --json`) and move
   each one to `needs_audit`:
   ```sh
   itil record move GRD-1 needs_audit
   ```
4. **Audit and refactor** each `needs_audit` guardrail (with checker verification; escalate to the owner in plain
   language only for a genuine product trade-off):
   - **Still valid as-is:** `itil record move GRD-1 active`.
   - **Split into two:** create the replacement `GRD` records, link them (`itil link add GRD-3 relates_to GRD-1`), set
     `superseded_by` and updated `rationale` on `GRD-1`, and `itil record move GRD-1 retired`.
   - **Merge / retire redundant:** record why (and the verifying role) in `rationale` and `itil record move GRD-1 retired`.
   - **Recalibrate conflicting thresholds:** update `red_line` / `safety_margin` and `rationale`, link conflicting
     guardrails (`itil link add GRD-2 relates_to GRD-1`), and move back to `active`.
5. Activate the new guardrail once baselined, verified, and audited:
   ```sh
   itil record move GRD-2 active
   ```

## 6. Release-lifecycle checkpoints (`REL-n`)
Metrics stay agent-side; tie creation, measurement, and pruning to the release cycle instead of routine tasks:
- **Release planning (`planned`):**
  1. `planner` reads `guardrails_warning` and `misfits_open` for scopes touched by the release's `REQ-n` items and
     schedules margin-widening or misfit-encoding work before risky changes in those scopes.
  2. Only when the release introduces a **new domain or risk surface**, `planner` proposes new `GRD` records in
     `proposed` state linked `relates_to REL-n`. Do not propose new guardrails on `smallfix`-only patch releases unless
     the bug itself was a misfit.
  3. `inspector` verifies each proposed `GRD` once baselined; `main` moves verified ones to `active`.
- **Milestone & final test (`built` → `tested`):**
  - `inspector` (milestone check) and `release-tester` (final test / benchmarks, under `itil reserve`) run active
    measurements in touched scopes and report values; `main` records `current_value` + `zone`.
  - Both `guardrails_breached` and `guardrails_needs_audit` must be clear for touched scopes before `REL-n` moves to
    `tested`.
- **Owner acceptance (`tested` → `deployed`):**
  - Any unacceptable symptom reported by the owner or `release-tester` while active guardrails were `safe` is logged as
    a `MIS` linked `caused_by REL-n` (or its `PRB-n`).
- **Release close (`deployed` → `closed`):**
  - Add a short plain-language Guardrails summary to the RC record (`ctxm/releases/`) — e.g., healthy count, any metric
    incidents resolved, and any new/retired guardrails (no raw threshold approval needed).
  - Move any `active` `GRD` that stayed `unmeasured` across the entire release to `needs_audit` so `inspector` /
    `problem-solver` either fixes its measurement or retires it.

## 7. Handling metric incidents
1. **Valid breach (real regression):**
   ```sh
   itil record create incident --title "Frame time P95 breached red line" --scope performance --set priority=1
   itil link add INC-1 affects GRD-1
   ```
   Fix the product (never the threshold), re-measure into `safe`/`warning`, update `GRD-1`, and close `INC-1`.
2. **Broken, flaky, or nonsensical metric (false positive):**
   ```sh
   itil record create incident --title "Flaky benchmark causes false breach on GRD-1" --scope performance --tag metric-incident --set priority=2
   itil link add INC-2 affects GRD-1
   itil record move GRD-1 needs_audit
   ```
   Moving `GRD-1` to `needs_audit` **quarantines** it (pauses `guardrails_breached` without silently deleting it).
   `problem-solver` fixes the measurement script or proposes a recalibration/retirement with evidence; `inspector` or
   `reviewer` verifies; `main` records the evidence and verifying role in `rationale`, moves `GRD-1` to `active` (or
   `retired`), and closes `INC-2`.
3. **Blind spot / Goodharting (false negative):** capture a `MIS` (Section 4) and run Section 5.
4. **Conflicting or dead guardrails (paralysis / bloat):** move affected `GRD`s to `needs_audit` and log an `INC`
   tagged `metric-incident`. Resolve measurement/redundancy issues agent-side with two-role verification; if two valid
   guardrails represent a genuine product trade-off, tag `owner` on the `INC` and ask the owner in **plain language**
   with two concrete options.

## 8. Never
- Never let a worker (`foundation-worker`, `standard-worker`) create, edit, loosen, or retire a `GRD`.
- Never activate a `GRD` without running its measurement to a real baseline and getting a checker role's verification.
- Never loosen `red_line` or `safety_margin`, or move an active `GRD` to `retired`, without two-role verification and
  recorded evidence in `rationale`.
- Never update `current_value` without updating `zone` in the same `itil record set` command.
