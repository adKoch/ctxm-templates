## Delivery
When the brief says the piece goes to the game: keep the parts the game moves, swaps or attaches to as separate nodes
named as the parts, put markers (`{{ marker_prefix }}<name>`) on or under their parts as the contract says, and write
in the README which node or joined mesh each part ended up in, and its `ready` block. Export the `.glb` into your
folder and run `scripts/check-ready.sh <your folder>` until it passes. Never write into `ready/`: main moves the file
there once the owner accepted it.
