## Delivery
When the brief marks the piece as a `deliverable` for the game (following `{{ agent_dir }}/rules/art-godot-delivery.md`):
- Keep parts the game moves, swaps, or attaches to as separate nodes named as the parts; finer sub-parts created for
  feedback may join into their parent game node or static mesh as long as the README maps every part.
- Put markers (`{{ marker_prefix }}<name>`) on or under their parts as `ready/guidelines/README.md` specifies.
- When iterating a piece that already exists in `ready/`, preserve existing node names, markers, origin/scale, and
  animation clip names unless the brief explicitly authorizes a breaking contract change.
- Write in the piece README which node or joined mesh each part ended up in, plus its fenced `ready` block.
- Export the `.glb` (or agreed 2D export) into your piece folder and run `scripts/check-ready.sh <your folder>` until
  it passes. Never write into `ready/` or `ready/index/`: main promotes the file once the owner approves the iteration.
