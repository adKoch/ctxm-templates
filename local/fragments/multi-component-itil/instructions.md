## Components: shared resources (itil)
Tests with in-memory doubles of the ports need no reservation. An integration or end-to-end run that starts real
components takes what it shares first (the itil skill, Shared resources):
- **A fixed port** of a component server: one `resource` per port, titled `port <n>`. Prefer a free port chosen at
  start; reserve only what is fixed.
- **A shared test database, queue or other backing service**, and **an external sandbox** (a hosted adapter's test
  account): one `resource` each, reserved for the run, never written to without it.
Main creates each as a `resource` record the first time the project has one.
