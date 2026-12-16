## Guardrails (negative metrics)
- **Qualitative goal, agent-owned boundaries:** stakeholder intent and plain-language feedback steer *what* we build;
  **guardrails** (negative metrics) define *what must not happen*. Agents own defining, baselining, measuring, and
  calibrating guardrails; escalate to the owner in plain language only for genuine product trade-offs, never raw
  threshold tuning.
- **Two-zone thresholds:** every active guardrail has a **red line** (hard limit) and a **safety margin** (buffer).
  **Breached:** stop normal work in that scope and fix the product (or quarantine via a metric incident if the metric
  itself is broken). **Warning:** widen the margin before taking on risky changes in that scope. **Safe:** satisficed;
  stop optimizing that metric.
- **Two-role check & baseline rule:** workers never edit, loosen, or retire a guardrail. Every activation,
  recalibration, or retirement requires a real baseline measurement, recorded rationale, and verification by a checker
  role (never the role whose task is blocked).
- **Reactive discovery & mandatory audit:** whenever an unacceptable outcome occurs while guardrails are green, log a
  **misfit**, encode a new guardrail, and **audit every related guardrail** in the same scope (split, merge/retire, or
  recalibrate).
- Full rules: `{{ agent_dir }}/rules/guardrails.md`. Workflow: the `guardrails` skill.
