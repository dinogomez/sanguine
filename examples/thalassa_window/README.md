# Thalassa in a browser

The same sea as `examples/thalassa`, bit for bit, compiled to WebAssembly and drawn with WebGL 2. One file, no server,
nothing loaded from anywhere.

```bash
blood build --release examples/thalassa -o out/thalassa
out/thalassa 2 bits=7 20000 one.rough         # a sea to begin with
examples/thalassa_window/build.sh one.rough   # makes out/thalassa.html
```

WebAssembly needs a clang as new as Blood's own; `BLOOD_CC` says where one is, if the system's is older. A `.rough` file
is a sea with its places in fewer bits, which makes the page smaller; it goes on from there a little differently.

One can turn the view, come closer, follow a body until it dies, and see what each cell does, what the body wants, and which
species come from which. A new sea from nothing starts at any seed. The arrow keys, `+` and `-` do what the mouse does.

## How it is drawn

`window.blood` hands the page plain numbers: `look` for everything there is to see, `one` for a single body. The page runs
the sea in a worker, so that it stays smooth however long a tick takes, and draws what lies between two ticks.

- **Every particle is a ball** that a shader works out for each pixel, so it costs four corners. Cells touch, and are shaded
  by how many others crowd round them, so one sees the folds of a body.
- **No walls.** The sea is drawn on all sides of itself. Whoever looks far enough sees the same bodies again.
- **Colour** is the body's own, which is also the colour of light that it lives on, a little different for each of its
  types. *Show what cells do* paints the eight jobs instead.
- **Glow and mist** come from a small, blurred copy of the picture.
- **Names** are made from the genes of the first of a species, so a species has the same name wherever the sea is opened.

A film without a graphics card sets `CLOCK` and `MOMENT` itself; the page then draws exactly that moment.
