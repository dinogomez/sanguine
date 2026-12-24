# Thalassa in a browser

The same sea as `examples/thalassa`, bit for bit, compiled to WebAssembly and drawn with WebGL 2. One file, no server,
nothing loaded from anywhere.

```bash
blood build --release examples/thalassa -o out/thalassa
out/thalassa 1 1000 tick-1000.rough 29000 tick-30000.rough
examples/thalassa_window/build.sh tick-30000.rough tick-1000.rough   # makes out/thalassa.html
```

WebAssembly needs a clang as new as Blood's own; `BLOOD_CC` says where one is, if the system's is older. A `.rough` file
is a sea with its places in fewer bits, which makes the page smaller; it goes on from there a little differently. The page
opens with the first one and offers all of them under the names of their files, about 1 MB each.

One can turn the view, come closer, follow a body until it dies, and see what each cell does, what the body lives on and
wants, what it has learnt, how far it got, who eats whom, and which species come from which. *Hunter*, *Prey* and *Shoal* look for
one worth following. A new sea from nothing starts at any seed; it is narrower, so that time goes faster in it. The arrow
keys, `+`, `-`, `h`, `p`, `s` and the space bar do what the mouse does.

## How it is drawn

`window.blood` hands the page plain numbers: `look` for everything there is to see, `one` for a single body. The page runs
the sea in a worker, so that it stays smooth however long a tick takes, and draws what lies between two ticks.

- **Every particle is a ball** that a shader works out for each pixel, so it costs four corners. It is as large as it is in
  the sea, but for dust and dead flesh, which are drawn smaller so that they hide nobody.
- **Colour** tells species apart: each has its own, made from the same number as its name, and it is the same in the tree. Gills
  have that colour, and what other cells do shifts it round the colour circle, so that organs stand out. The menu gives each
  of the eight jobs one colour in all bodies instead, or colours bodies by what they have lived on: light, dust or flesh.
- **Fear and meals** can be seen: whoever is bitten or has a hunter right beside it flashes, and jaws glow while they swallow.
- **Who hunts whom.** Around the body that is followed everybody goes dark but the one it could bite next and the one it has
  to fear most. The panel names both, and a click on either follows that one. In a shoal its whole species stays lit.
- **No walls.** Every particle is drawn where it is nearest to the middle of the picture, the short way round, so there is
  no edge: the sea goes on until it is lost in the dark. Whoever moves along far enough comes back to the same bodies.
- **Glow and mist** come from a small, blurred copy of the picture.
- **Names** are made from the genes of the first of a species, so a species has the same name wherever the sea is opened.

A film without a graphics card sets `CLOCK` and `MOMENT` itself; the page then draws exactly that moment.
