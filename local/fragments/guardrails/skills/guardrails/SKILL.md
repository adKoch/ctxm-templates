---
name: guardrails
description: How to apply the constraint-driven (via negativa) negative-metrics workflow in this project - logging misfits, defining guardrails with red lines and safety margins, evaluating safe/warning/breached zones, and running the mandatory scope audit/refactor loop whenever a new guardrail is discovered. Use when a failure mode is discovered, before shipping or completing work, or when recalibrating, splitting, merging, or retiring guardrails.
---
# Using Guardrails

This project steers by qualitative stakeholder intent and enforces quality through **negative metrics (guardrails)**
defined in `{{ agent_dir }}/rules/guardrails.md`.

Unless another template (such as `guardrails-itil`) maps guardrails onto a tracker, keep the guardrail register in
`guardrails/register.md` and misfits in `guardrails/misfits.md`.

## 1. Checking guardrails before completing work
1. Identify the scopes touched by the current work.
2. Measure every active guardrail in those scopes using its declared measurement method.
3. Classify each guardrail's zone:
   - **Breached:** stop and remediate before finishing work.
   - **Warning:** either widen the margin now or record a follow-up before taking on more risk in that scope.
   - **Safe:** stop optimizing this metric and proceed with stakeholder work.

## 2. Capturing a newly discovered misfit
Whenever an output or outcome is unacceptable despite all existing guardrails being `safe`:
1. Record the **misfit**: what was observed, why it is unacceptable, what change or activity revealed it, and its scope.
2. Triage agent-side whether it is a one-off anomaly (dismiss with rationale) or a recurring failure mode to encode as
   a guardrail.

## 3. Encoding a new guardrail & running the mandatory audit
Before marking a new guardrail `active`:
1. Specify **scope**, **measurement**, **direction** (`below` or `above`), **red line**, **safety margin**, and
   **rationale**.
2. **Run the measurement once** to establish a real baseline value; never activate an unbaselined guardrail.
3. Have a **checker role** (independent of the blocked worker) verify that the measurement reflects the real failure
   mode and the thresholds are grounded in the baseline or a hard system limit.
4. List every existing `active` guardrail in the same scope (and any scope known to trade off against it) and audit:
   - **Split** an existing guardrail that conflates two distinct concerns.
   - **Merge or retire** a guardrail made redundant by the new one.
   - **Recalibrate** conflicting thresholds and document the trade-off (escalate to the owner in plain language only if
     the conflict is a genuine product trade-off).
5. Activate the new guardrail and update the register.

## 4. Handling metric incidents (recalibrating, fixing, or retiring)
- **Valid breach:** fix the product, not the threshold, and re-measure back into `safe` or `warning`.
- **Broken, flaky, or nonsensical metric:** log a metric incident and **quarantine** the guardrail in audit state so it
  does not falsely block unrelated work. Diagnose and fix the measurement, or propose a recalibration/retirement with
  evidence; a checker role verifies the change before returning it to `active` or `retired`.
- **Conflicting or dead guardrails:** move conflicting or persistently unmeasured guardrails to audit; prune or fix
  agent-side and escalate only genuine product trade-offs to the owner in plain language.
- Record the decision and rationale in the guardrail's history; never delete past guardrails silently.
