## Project group (umbrella session)
This root directory sits above the sibling sub-project repositories (`{{ subprojects }}`, with parallel checkouts in
`{{ worktrees_dir }}/`). It is **the owner's high-level design, roadmap, and cross-project decision space** for
**{{ group_name }}** — kept to plain Markdown and lightweight reference artifacts so it stays fast to traverse and free
of build or engine clutter.
- **Sub-project boundary:** Each nested sub-project owns its own Git history, dev shell, and `ctxm` setup. Peek into
  sub-projects read-only only when concrete implementation or asset facts are needed; **never edit files inside nested
  sub-projects from a root session unless the owner explicitly asks**.
- **Upstream canon vs. scratch:**
  - `{{ design_doc }}` & `{{ roadmap_doc }}` — current settled design, scope, and milestone truth (**upstream canon**
    shared with sub-projects via `../`).
  - `{{ decisions_doc }}` — chronological log of settled cross-project decisions (`YYYY-MM` → `YYYY-MM-DD`, newest
    first, each naming `Affects:`). **Upstream canon** shared with sub-projects.
  - `{{ discussions_doc }}` — open conversations, brainstorms, options, and unsettled questions (`YYYY-MM` →
    `YYYY-MM-DD`, newest first). **Root scratch/dialogue only** — sub-projects never treat it as settled truth.
- **Idea promotion loop:** Explore unsettled options and trade-offs in `{{ discussions_doc }}` first. Once the owner
  settles a decision, record it at the top of `{{ decisions_doc }}` (with `Affects:`), update `{{ design_doc }}` and/or
  `{{ roadmap_doc }}` (including their `Last updated:` date), and mark the `{{ discussions_doc }}` entry `Settled`.
- **Plain language:** Discuss user/player experience, goals, pacing, readability, and system trade-offs in plain
  language — zero internal code or engine plumbing jargon unless asked.
- **Session startup:** Glance at the top of `{{ decisions_doc }}` and `{{ discussions_doc }}` for the latest dated
  activity, then read `{{ design_doc }}` and `{{ roadmap_doc }}` as needed for the topic at hand.
- Full rules: `{{ agent_dir }}/rules/project-group.md`.
