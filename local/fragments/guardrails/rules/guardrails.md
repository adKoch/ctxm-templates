{% if tool_format == "antigravity" %}---
trigger: always_on
description: Constraint-driven project management guardrails — stakeholder intent, negative metrics, red lines, and safety margins.
---
{% endif %}# Guardrails (Constraint-Driven Operating Rules)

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

## Ownership & separation of powers
- **Owner owns intent and symptoms (plain language):** the owner steers what to build and reports unacceptable
  outcomes ("this feels laggy", "builds are too slow", "this broke"); the owner does not need to validate raw threshold
  numbers.
- **Agents own metrics, baselines, and calibration:** agents translate risks and misfits into guardrails, run
  measurements, and keep thresholds calibrated.
- **Two-role check (no self-grading):** workers never create, loosen, or retire a guardrail. Every activation,
  recalibration, split, or retirement is proposed by one role and independently verified by a checker role (never the
  role whose task is blocked) against an observed baseline or hard system limit.
- **Baseline before activation:** a proposed guardrail is never activated until its measurement has been run and
  produced a real baseline value.
- **Escalate to the owner only for product trade-offs:** interrupt the owner in plain language only when two valid
  guardrails genuinely conflict or a real breach cannot be resolved within scope (present the user-visible trade-off
  and concrete options, not raw threshold tuning).

## Two-zone operating rule (satisficing)
Every measured guardrail sits in one of three zones:
- **Breached** (beyond the red line): hard gate. Do not ship or mark work done in this scope until back inside the red
  line—unless the metric itself is broken (handle as a **metric incident** below).
- **Warning** (between the red line and the safety margin): drift alert. Prioritize work that moves the metric back
  into the safe zone before taking on risky changes in the same scope.
- **Safe** (beyond the safety margin): **satisficed.** Do not keep maximizing distance from the threshold—over-optimizing
  one negative metric turns it back into a competing KPI that steals effort from stakeholder value.

## The reactive loop & metric incidents
Run the reactive loop whenever work reveals a new failure mode or a release expands into a new domain:
1. **Capture the misfit:** record what went wrong even though existing guardrails were green (observed behavior vs.
   expected boundary).
2. **Encode & baseline the guardrail:** define a measurable negative metric with a red line, safety margin, and
   measurement method, run it to establish a real baseline, and have a checker role verify it.
3. **Audit related guardrails (mandatory):** before activating the new guardrail, inspect every active guardrail in the
   same scope (and any directly conflicting scope):
   - **Split** a broad guardrail that conflates two distinct failure modes.
   - **Merge or retire** redundant or obsolete guardrails so the feasible region does not collapse to zero.
   - **Recalibrate** conflicting thresholds and record the explicit trade-off (escalating to the owner in plain language
     only if it is a real product trade-off).

Handle the four kinds of **metric incidents** explicitly:
1. **Real regression (valid breach):** fix the product, never the threshold; re-measure back into `safe` or `warning`.
2. **Broken, flaky, or nonsensical metric (false positive):** log a metric incident, **quarantine** the guardrail for
   audit (pausing the hard gate without deleting it), diagnose and fix the measurement or recalibrate/retire with
   two-role verification and recorded rationale.
3. **Blind spot / Goodharting (false negative):** all guardrails are `safe`, yet a real failure or owner complaint
   occurred. Log a misfit and run the reactive loop.
4. **Conflicting or dead guardrails (paralysis / bloat):** move conflicting or persistently unmeasured guardrails to
   audit; resolve measurement/redundancy issues agent-side and escalate only genuine product trade-offs to the owner.

## Anti-patterns to refuse
- **Silent threshold loosening:** never move a red line or retire a guardrail just to unblock a task; every change
  requires two-role verification and recorded evidence in `rationale`.
- **Unbaselined guardrails:** never activate a guardrail whose measurement has not been run at least once.
- **Infinite margin chasing:** never spend cycles improving an already-safe guardrail at the expense of stakeholder work.
- **Unpruned accumulation:** never add guardrails indefinitely without auditing related ones and pruning dead ones; an
  over-constrained system becomes paralyzed.
