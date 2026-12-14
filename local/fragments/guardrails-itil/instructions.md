## Guardrails (itil)
- Guardrails and misfits live in `itil` as `guardrail` (`GRD-n`) and `misfit` (`MIS-n`) records, installed once from
  `{{ agent_dir }}/skills/guardrails-itil/guardrails-pack.toml` (`itil pack import`). How to run the loop: the
  `guardrails-itil` skill.
- **Scopes enforce the audit boundary:** enable built-in `scope` (`itil builtin set scope on`) and assign every
  `guardrail` and `misfit` to its domain scope (e.g., `latency`, `cost`, `security`, `ux`).
- **Two-zone gate:** after measuring a guardrail, update both `current_value` and `zone` (`safe`, `warning`,
  `breached`) in one `itil record set` call. Do not mark work done or ship while `itil record list --view
  guardrails_breached --json` returns any record in the touched scope.
- **Reactive audit loop:** when a new `guardrail` is created in a scope, move every other `active` guardrail in that
  scope to `needs_audit`, review them (split, merge, retire, or recalibrate), and return surviving ones to `active`.
  Link splits/replacements with `superseded_by` and `relates_to`; link encoded misfits with `GRD-n resolves MIS-n`.
- **History is the audit log:** threshold changes and retirements stay in `itil record history <GRD key>` with the
  owner's rationale in `rationale`; never silently loosen thresholds or delete records.
