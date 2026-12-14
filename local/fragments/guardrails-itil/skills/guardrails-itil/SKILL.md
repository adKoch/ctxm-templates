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
1. Create the guardrail in `proposed` state and link it to the misfit:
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
     --set rationale="Prevents mobile checkout abandonment (MIS-1)"
   itil link add GRD-2 resolves MIS-1
   itil record move MIS-1 encoded
   ```
2. **Flag related guardrails for audit:** list every other `active` guardrail in the same scope (`itil record related
   GRD-2 --json` or `itil record list --type guardrail --state active --where 'scope=performance' --json`) and move
   each one to `needs_audit`:
   ```sh
   itil record move GRD-1 needs_audit
   ```
3. **Audit and refactor** each `needs_audit` guardrail with the owner:
   - **Still valid as-is:** `itil record move GRD-1 active`.
   - **Split into two:** create the replacement `GRD` records, link them (`itil link add GRD-3 relates_to GRD-1`), set
     `superseded_by` and updated `rationale` on `GRD-1`, and `itil record move GRD-1 retired`.
   - **Merge / retire redundant:** record why in `rationale` and `itil record move GRD-1 retired`.
   - **Recalibrate conflicting thresholds:** update `red_line` / `safety_margin` and `rationale` with owner approval,
     link conflicting guardrails (`itil link add GRD-2 relates_to GRD-1`), and move back to `active`.
4. Activate the new guardrail once audited and measured:
   ```sh
   itil record move GRD-2 active
   ```

## 6. Never
- Never loosen `red_line` or `safety_margin`, or move an active `GRD` to `retired`, without owner approval and an
  explicit `rationale` update.
- Never update `current_value` without updating `zone` in the same `itil record set` command.
