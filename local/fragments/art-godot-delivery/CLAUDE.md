## Delivery to the game (Godot)
- **Accepted models go to `ready/`** as `.glb` files, committed, so the game needs no Blender. Only main puts a file
  there, and only after the owner accepted it. The game takes them from `ready/` with its own import script; nothing
  here writes into `{{ game_repo }}`.
- **The contract** is `ready/guidelines/README.md`, the project's own: axes, units and origin, the front, clip names,
  materials, and per kind of model what the game expects. A change to it is the owner's decision and is announced to
  the game in the round's changes.
- **Part names reach the game.** A part the game moves, swaps or attaches to (a barrel that turns, a socket, a
  variant) stays its own node, named as the part. Everything else may be joined into one mesh for performance; the
  piece's README parts list says, for every part, the node it is or the mesh it was joined into.
- **Markers** are empty nodes named `{{ marker_prefix }}<name>` (a muzzle, a hit point, a socket), each a child of the
  part it belongs to and listed with it in the README.
- **`scripts/check-ready.sh <piece>`** must pass before a file enters `ready/`: the `.glb` loads in headless Godot;
  every part the README lists as a node exists with its name, every marker with its name and parent; the scale against
  the 1 m cube; the size in triangles and draw calls within the piece's README. It checks facts, never looks. If the
  project does not have it yet, write it before the first delivery.
- **Looks are judged in the game's look:** the viewer renders the piece in Godot with the light, colours and camera
  read from `{{ game_repo }}`, and the artifact shows that render beside the neutral one, for anything whose colour,
  light or effect matters.
- `ready/index/` keeps one line per delivered file: its piece, its round, the source commit, the date.
