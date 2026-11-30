## Work records (itil)
- The project's work state lives in an `itil` database at `{{ itil_db }}` (relative to the project root, ignored by
  git). Every command runs with `ITIL_DB={{ itil_db }}`, or `--db {{ itil_db }}`. How to use it: the `itil` skill.
- Records track **state**: what is open, who holds it, what it depends on. Long text (requests, plans, findings) stays
  in Markdown files; a record's description names its file, and the file names its record key.
- Which type holds what: a request set is a `service_request` (`REQ-`), a plan item or direct task a `task` (`TSK-`),
  a defect a `problem` (`PRB-`), a change merged to `main` outside a plan a `change` (`CHG-`), a release candidate a
  `release` (`REL-`). Name records by key everywhere: commits, Markdown, messages.
- Main creates records and moves them through their states; a worker moves only its own item (`in_progress`, then
  `done` once merged is main's). Every agent reads, with `--json` when a script or agent consumes the output.
- A shared resource (a test database, a port, a device, a runner) is used only under a reservation: `itil reserve`
  before, `itil release` after. Exit code 3 means someone else holds it: wait or tell main, never use it anyway.
- Never edit or delete the database file directly, and never set `ITIL_NOW` outside tests.
