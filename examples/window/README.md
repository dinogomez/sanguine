# Window

Primordia in a browser: the same world as `examples/primordia`, bit for bit, compiled to WebAssembly and drawn
with WebGL 2. One file, no server, nothing loaded from anywhere.

```bash
blood build --release examples/primordia -o out/primordia
out/primordia 1 20000 now.ark                 # a world to begin with
examples/window/build.sh now.ark              # makes out/window.html
```

WebAssembly needs a clang as new as Blood's own; `BLOOD_CC` says where one is, if the system's is older.

`window.blood` hands the page plain numbers: `look` for who is where, with what pieces, and where they were a
tick ago; `count` for the curves; `one` for a single creature, with what it wants and how much it has learnt. The
page runs the world in a worker, so that it stays smooth however long a tick takes.

## How it is drawn

Everything is still a ball, a box, a cone or a plate, one instance for each piece. What makes a body of them is light:

- **Glass.** Pieces shine at their rims and are clear in the middle, as living things are under a microscope with light from
  the side. A shader works the shape out for every pixel, so a piece costs four corners. Plates are leaves with veins.
- **Joints.** `look` says how thick a piece is where it meets its stem, and both are drawn as thick there, so a limb
  is one strand and not a string of beads.
- **Muscle** swells and glows as it pulls. One can see the wave that runs down a body and moves it.
- **Between ticks** pieces are bent in the vertex shader, and hearts follow a curve that keeps their speed.
- **Far and near.** From afar plants are a haze and eaters are stars in the colour of what they live on, with a tail
  where they swam. Close up colours say what a piece is for.
- **One at a time.** Whoever is followed is lit and all others are dimmed. The dotted line goes to what it wants.

A film without a graphics card sets `CLOCK` and `MOMENT` itself; the page then draws exactly that moment.
