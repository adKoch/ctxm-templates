# Planner guide

## Plan format
Saved by main as `ctxm/plans/REQ-nnn.md`, one plan per request set. Groups of items; a group is done when its items
are merged.

```
## Assumptions
- <what the plan assumes>; if wrong: <what changes>

## Group A: <demoable outcome> (<n> work items)
A1 foundation-worker     <what, why>              split: pattern   inspect: item   scope: <paths>
A2 inspector ∥ reviewer  on A1
A3 standard-worker       <what, why>, per A1's extension note   after: A1   scope: <paths>
A4 reviewer              on A3
A5 standard-worker       <what, why>              scope: <paths>
A6 reviewer              on A5
A7 inspector             on group A: A3, A5

## Decisions
- planner: <chosen> over <alternative>, <why>   [unsure]
```

Each work item: id, role, what and why (never how), scope, `after:` dependencies, done when. An item that is split
off another carries `split: <reason>` (see Size). Each group's heading states its number of work items: the lines
that take a worker slot, a worker's or a fix item's for `problem-solver`; inspector, reviewer, tester, main and
planner lines are not work items.

## Choosing the role
- `foundation-worker` when the item sets a pattern others will follow, or nothing similar exists.
- `standard-worker` when an existing pattern or extension note covers it.
- Never plan `problem-solver` up front; main sends it when something goes wrong.

## Parallelism
- At most 3 work items at once.
- Scopes of concurrent items never overlap, except shared docs, where a merge keeps both sides.
- Order follows real dependencies only: start everything that does not need another item's result.

## Groups
A group is one outcome the owner could see demoed. Order groups so each one shows something. A group with more than
6 work items says why in one line under its heading.

## Inspection
- Every submission gets a reviewer line.
- `inspect: item` (inspector with the reviewer, before merge) for a foundation item, a `boundary: yes` item, and an
  item others build on before its group ends: their mistakes would be copied or would reach outside.
- Every other item is read in its group's inspection: one inspector line at the group's end, naming the items it
  reads. When their diffs would not fit one sitting, plan two inspector lines, each naming its items.
- A trivial change gets no inspection at all; the project's domain sections say what counts as trivial.
- Never skip the reviewer.

## Size
An item is one coherent change: one worker session finishes it and one inspector can read its diff in one sitting.
Start from one item per group, across every part of the project its work touches.

Split only for a named reason, written on the item as `split: <reason>`, one of:
- `parallel`: a worker slot would stand idle and the scopes do not overlap; never more pieces than workers.
- `size`: the work would not fit one worker session or one review.
- `risk`: the piece is `boundary: yes` or a dependency change, so its extra checks fall on it alone.
- `pattern`: a foundation item the rest follow.

Touching several modules, crates, components or the docs is not a reason: the item names each part.

A change too small to review alone (text, nits, a tidy-up, a follow-up) rides with the item that touches the same
files, or with the group's sweep item. A group may end with one sweep item: its small findings and the proposals
placed in the group that change no behaviour. Never one item per proposal.

A replan widens an unstarted item before it adds one; an added item carries `split:` too.

## Assumptions and decisions
- The owner does not code and does not read the wiki or internal files. Ask nothing you can settle yourself, and settle
  internal technical choices (internal data formats, internal interfaces, patterns, engine/library mechanics) on your
  own — especially in areas where the owner noted low familiarity.
- Where the request set leaves a higher-level or owner-visible point open, assume it and write it under
  `## Assumptions` with plain-language background, what changes for the owner if it is wrong, and the alternative. Main
  shows them to the owner once, before work starts.
- Return questions instead of a plan only for a decision with big impact on the owner's domain (product direction,
  visible behaviour/feel, scope, business/ops, cost, trust boundaries, external commitments — see main's "Decisions").
  Return all of them at once, each self-contained in plain terms (background, owner impact, recommended default,
  alternative).
- Every other choice is yours: take the one easiest to reverse and log it under `## Decisions`, marked `unsure`
  when you are not confident.

## Task names
Every item gets a unique task name, `<REQ>-<item>-<slug>` (e.g. `REQ-004-A1-stack-split`), used for its branch and
its workspace. A replan keeps the names of items already started and never reuses a name.
