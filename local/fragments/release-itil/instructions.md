## Releases
- **Release record:** one `release` per version, titled `v<x.y.z>`, created with the release plan; each request set
  assigned to the release is linked `relates_to` it. Moves: `built` when the release scope is merged, `tested` when
  the final test passes, `deployed` when the owner approves and `v<x.y.z>` is tagged, `closed` once the changelog is
  out; `cancelled` if the owner drops the version. Each RC record (`ctxm/releases/`) opens with the release key.
- **Small items:** when a `direct` or `smallfix` task merges, link it `relates_to` the next release (the one still
  `planned`). The RC record's "small items merged since the last release" is that release's linked tasks tagged
  `direct` or `smallfix` (`itil record related <REL key> --json`).
- **Tests:** give `release-tester` the release key with its task name. Each defect it returns becomes a `problem`
  linked `affects` the release and the request set of the requirement it breaks; its fix item links `resolves` it.
  A milestone or final test is not a record.
- **Patch release:** its own `release` record; the smallfix tasks it ships are linked to it, and a patch made only of
  merged smallfixes takes them from the records instead of a plan.
