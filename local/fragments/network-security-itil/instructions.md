## Security: records and resources (itil)
- A `boundary: yes` item's task is tagged `boundary`. A decision that is the owner's (a bind address, a loosened check,
  a new write operation, a new dependency) is tagged `owner` on the record that waits for it, until they answer.
- A server started for an abuse-case or end-to-end run binds loopback; on a fixed port it runs only under a
  reservation of that port (one `resource` per port, titled `port <n>`; the itil skill, Shared resources). Prefer a
  free port chosen at start. Test tokens and secrets are new per run and never shared between runs.
- Main creates each port as a `resource` record the first time the project has one.
