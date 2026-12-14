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
- **Markers** are the named points and data the game reads (sockets, a muzzle, a clip's shot or hit frames), named
  `{{ marker_prefix }}<name>`: an extras key on the node they belong to, or a child node of it, as the contract says.
  Each is listed with its node in the README. A marker delivered before the prefix keeps its name: the game uses it.
- **`scripts/check-ready.sh <piece>`** must pass before a file enters `ready/`. It reads the fenced `ready` block of
  the piece's README (the file, its nodes and parents, its markers, its size, its triangles and draw calls; the form
  is in the contract) and checks it against the `.glb` as headless Godot loads it: facts, never looks. If the project
  does not have it yet, write it before the first delivery.
- **Looks are judged in the game's look:** the viewer renders the piece in Godot with the light, colours and camera
  read from `{{ game_repo }}`, and the artifact shows that render beside the neutral one, for anything whose colour,
  light or effect matters.
- `ready/index/` describes every delivered file for the game: its piece, nodes, markers and cost, the source commit
  and the date.
