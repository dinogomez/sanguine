# Working on Sanguine

- `export PATH=$HOME/.blood/bin:$PATH`. Then `blood check` and `blood test`, one after the other, not at once.
- Learn Blood from `blood guide`, not from memory. It is young and changes. The version is pinned in `workspace.blood`; do not raise it as a side effect of other work.
- Nothing about Lazarus Abyss belongs here: no classes, mobs, rooms, rules or art. This repository is public and the game's is not.
- No code for needs the game does not have. Comments say why, for someone new.
- After a change to drawing, look at the picture of `demo --shot`, and of the game's two rooms. A change that should not alter the picture must leave it identical, byte for byte.
- Claims about speed need a measurement on the same PC, before and after.
- The game pins a commit of this repository. Push here first, then move the pin in the game.
