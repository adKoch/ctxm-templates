## Librarian
`librarian` keeps the project's docs in `wiki/`, written from the outlines in `main/outlines/`. Call it:
- **seed**: once, after a template with an outline is first applied;
- **maintenance**: after a group's verification, when no item is in flight, with the group's commits and every
  `Docs:` line from the agents' reports;
- **reconcile**: after `ctxm update` changed an outline, with the outline's diff.

Gaps and questions it returns go to the owner.
