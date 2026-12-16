## Work records (itil)
- The project's work state lives in an `itil` database at `{{ project.path }}/{{ itil_db }}`, in the main checkout
  (ignored by git). Sessions that read `{{ agent_dir }}/settings.json` get `ITIL_DB` set to it automatically, worktree
  sessions too, so run `itil …` as it is and never give another `--db`; if your agent does not load `ITIL_DB` from
  `{{ agent_dir }}/settings.json`, pass `--db {{ project.path }}/{{ itil_db }}` (or export `ITIL_DB`). How to use it:
  the `itil` skill.
- Records track **state**: what is open, who holds it, what it depends on. Long text (requests, plans, findings) stays
  in Markdown files; a record's description names its file, and the file names its record key. Name records by key
  everywhere: commits, Markdown, messages.
- Read with `--json` when a script or agent consumes the output.
- A shared resource (a test database, a port, a device, a runner) is used only under a reservation: `itil reserve`
  before, `itil release` after. Exit code 3 means someone else holds it: wait or say so, never use it anyway.
- Never edit or delete the database file directly, and never set `ITIL_NOW` outside tests.
- `itil` is maintained in a dedicated public repository (`https://github.com/adKoch/itil-mngr`). If you hit a bug or
  missing behavior in the `itil` tool itself, do not silently work around it: report it at
  `https://github.com/adKoch/itil-mngr/issues` (workflow questions at `.../discussions`, security issues privately at
  `.../security/advisories/new`).
