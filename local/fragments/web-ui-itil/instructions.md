## Web UI: shared resources (itil)
Component tests in the emulated DOM need no reservation. A run that needs one of these takes it first (the itil skill,
Shared resources):
- **A fixed port** (a dev server or a server under test that cannot pick a free one): one `resource` per port, titled
  `port <n>`. Prefer a free port chosen at start; reserve only what is fixed.
- **`browser`**: the real browser driven for what the emulated DOM cannot show (the CSP, layout, focus, real
  rendering, both themes, phone width), so two checks never share its profile or window.
Main creates each as a `resource` record the first time the project has one.
