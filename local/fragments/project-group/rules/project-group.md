{% if tool_format == "antigravity" %}---
trigger: always_on
description: Umbrella workspace rules — sub-project boundaries, upstream canon contract, newest-first decision/discussion logs, and promotion workflow.
---
{% endif %}# Project group rules

## 1. Role of the umbrella root & sub-project boundary
- This umbrella directory coordinates **{{ group_name }}** across sibling sub-project repositories (`{{ subprojects }}`),
  with parallel Git worktrees kept under `{{ worktrees_dir }}/`.
- Keep the umbrella root clean: plain Markdown documents and lightweight standalone reference prototypes (such as small
  self-contained `.html` visualizers) only — no build toolchains, engine caches, or package dependencies.
- **Do not edit nested sub-projects from here** unless the owner explicitly directs cross-project edits. Each nested
  sub-project has its own Git repository, `ctxm` managed-file guard, and domain rules; only read into sub-projects when
  you need concrete status or piece-level facts.

## 2. File map & upstream sharing contract

| File | Purpose | Shared with sub-projects (`{{ subprojects }}`)? |
| --- | --- | --- |
| `{{ instructions_file }}` | Root session bootstrap, boundaries, and project-specific taste/anchors. | No (umbrella session only) |
| `{{ design_doc }}` | Current settled design, pitch, domain rules, and core structure. | **Yes — Upstream Canon** |
| `{{ roadmap_doc }}` | Success metrics, content/feature scope, milestone ladder, and current snapshot. | **Yes — Upstream Canon** |
| `{{ decisions_doc }}` | Chronological log of settled cross-project decisions (`YYYY-MM` → `YYYY-MM-DD`, newest first). | **Yes — Check top for updates** |
| `{{ discussions_doc }}` | Open conversations, brainstorms, options, and unsettled questions (`YYYY-MM` → `YYYY-MM-DD`, newest first). | **No — Root scratch/dialogue only** |

Sub-project sessions may read `../{{ design_doc }}`, `../{{ roadmap_doc }}`, and `../{{ decisions_doc }}` as upstream
canon. They must **never** treat `../{{ discussions_doc }}` as settled truth.

## 3. Chronological logs & promotion workflow
Both `{{ decisions_doc }}` and `{{ discussions_doc }}` use strict **Month → Day** headings, **newest first**, so the
owner and any sub-project agent can scan top-down for changes since their last check:

```markdown
## YYYY-MM

### YYYY-MM-DD — Short Topic Title
- **Affects:** `source`, `art` (or `design`)
- **Summary / Notes:** ...
```

### How ideas move from discussion to canon
1. **Explore in `{{ discussions_doc }}`:** Capture the prompt, options, trade-offs, and rejected alternatives under
   today's `YYYY-MM` / `YYYY-MM-DD` heading.
2. **Promote when settled:** Once the owner makes a call:
   - Prepend a concise entry to `{{ decisions_doc }}` naming `Affects:`.
   - Update `{{ design_doc }}` and/or `{{ roadmap_doc }}` (and bump their `Last updated:` line) so current canon stays
     readable without replaying history.
   - Mark the corresponding `{{ discussions_doc }}` entry `Settled` (or prune resolved open bullets).

## 4. Communication style & session startup
- **Plain language first:** Frame trade-offs around goals, user/player feel, clarity, and scope cost rather than classes,
  nodes, schemas, or internal plumbing. Offer clear, opinionated recommendations when weighing breadth vs. depth, and
  ask concise questions only when a choice genuinely splits the direction.
- **Session startup checklist:**
  1. Check the top of `{{ decisions_doc }}` and `{{ discussions_doc }}` to see recent dated activity.
  2. Read `{{ design_doc }}` and `{{ roadmap_doc }}` for the topic at hand.
  3. Peek into `{{ subprojects }}` only when concrete implementation or asset status is needed.
