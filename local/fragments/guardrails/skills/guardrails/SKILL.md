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
2. Decide with the owner whether this is a one-off anomaly (dismiss with rationale) or a recurring failure mode to
   encode as a guardrail.

## 3. Encoding a new guardrail & running the mandatory audit
Before marking a new guardrail `active`:
1. Specify **scope**, **measurement**, **direction** (`below` or `above`), **red line**, **safety margin**, and
   **rationale**.
2. List every existing `active` guardrail in the same scope (and any scope known to trade off against it).
3. Audit each related guardrail:
   - Does the new metric reveal that an existing guardrail is actually two distinct concerns? **Split** it.
   - Does the new metric make an older guardrail redundant? **Merge or retire** the older one.
   - Do two guardrails now pull in opposite directions so the feasible region is too narrow? **Recalibrate** thresholds
     with the owner and document the trade-off.
4. Activate the new guardrail and update the register.

## 4. Recalibrating or retiring a guardrail
- Propose the change to the owner with: current thresholds, proposed thresholds, evidence of why the old boundary is
  wrong or obsolete, and any conflicting guardrails.
- Record the decision and rationale in the guardrail's history; never delete past guardrails silently.
