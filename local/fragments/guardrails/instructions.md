## Guardrails (negative metrics)
- **Qualitative goal, quantitative boundaries:** stakeholder satisfaction is never reduced to a numeric KPI. Stakeholder
  requests and feedback steer *what* we build; **guardrails** (negative metrics) define *what must not happen*.
- **Two-zone thresholds:** every active guardrail has a **red line** (hard limit, must never be crossed) and a **safety
  margin** (buffer). In the **breached** zone, stop normal work in that scope and remediate. In the **warning** zone
  (between red line and safety margin), prioritize widening the margin. In the **safe** zone, stop optimizing that
  metric and spend effort on stakeholder intent.
- **Reactive discovery & mandatory audit:** do not try to specify all guardrails upfront. Whenever an unacceptable
  outcome occurs while existing guardrails are green, log a **misfit**, encode a new guardrail, and **audit every
  related guardrail** in the same scope (split overloaded ones, merge or retire redundant ones, recalibrate conflicts).
- **No silent loosening:** raising a red line, shrinking a safety margin, or retiring an active guardrail is an explicit
  owner decision with recorded rationale—never done silently to make a change pass.
- Full rules: `{{ agent_dir }}/rules/guardrails.md`. Workflow: the `guardrails` skill.
