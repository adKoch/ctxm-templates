# Guardrails (Constraint-Driven Operating Rules)

## Core philosophy
1. **Stakeholder intent is the objective.** Do not invent synthetic positive KPIs to approximate stakeholder satisfaction;
   optimizing proxies invites Goodhart's Law.
2. **Failure modes are the constraints.** Express quality, safety, performance, cost, and process health as measurable
   **negative metrics (guardrails)**—things that degrade the project if they cross a boundary.
3. **The constraint set is a living model.** As the project grows or expands into new domains, new failure modes appear
   and old ones change shape. Guardrails evolve reactively with the problem space.

## Anatomy of a guardrail
Every active guardrail must define:
- **Scope / domain:** the area of the project it protects (e.g., `latency`, `cost`, `ux`, `security`, `workflow`).
- **Measurement:** how the current value is observed or computed (repeatable and objective).
- **Direction:** whether bad values are `above` or `below` the threshold.
- **Red line:** the hard boundary that must never be crossed.
- **Safety margin:** a buffer on the safe side of the red line.
- **Rationale:** what stakeholder harm or misfit this guardrail prevents.

## Two-zone operating rule (satisficing)
Every measured guardrail sits in one of three zones:
- **Breached** (beyond the red line): hard gate. Do not ship or mark work done in this scope until back inside the red
  line, unless the owner explicitly approves a recalibration.
- **Warning** (between the red line and the safety margin): drift alert. Prioritize work that moves the metric back
  into the safe zone before taking on risky changes in the same scope.
- **Safe** (beyond the safety margin): **satisficed.** Do not keep maximizing distance from the threshold—over-optimizing
  one negative metric turns it back into a competing KPI that steals effort from stakeholder value.

## The reactive loop
Run this loop whenever work reveals a new failure mode or the project expands into a new area:
1. **Capture the misfit:** record what went wrong even though existing guardrails were green (observed behavior vs.
   expected boundary).
2. **Encode the guardrail:** define a measurable negative metric with a red line, safety margin, and measurement method.
3. **Audit related guardrails (mandatory):** before activating the new guardrail, inspect every active guardrail in the
   same scope (and any directly conflicting scope):
   - **Split** a broad guardrail that conflates two distinct failure modes.
   - **Merge or retire** redundant or obsolete guardrails so the feasible region does not collapse to zero.
   - **Recalibrate** conflicting thresholds and record the explicit trade-off.

## Anti-patterns to refuse
- **Silent threshold loosening:** never move a red line or retire a guardrail just to unblock a task without owner
  approval and recorded rationale.
- **Infinite margin chasing:** never spend cycles improving an already-safe guardrail at the expense of stakeholder work.
- **Unpruned accumulation:** never add guardrails indefinitely without auditing related ones; an over-constrained system
  becomes paralyzed.
