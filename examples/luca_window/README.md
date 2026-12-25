# Luca in a browser

The same sea as `examples/luca`, bit for bit, compiled to WebAssembly and drawn with WebGL 2. One file, no server, nothing loaded
from anywhere.

```bash
blood build --release --lto full examples/luca -o out/luca
out/luca 58 60000 after-60000-ticks.sea
examples/luca_window/build.sh after-60000-ticks.sea    # makes out/luca.html
```

WebAssembly needs a clang as new as Blood's own; `BLOOD_CC` says where one is, if the system's is older. The page begins with the
first cell of sea 58, and offers the later ages that `build.sh` was given, under the names of their files.

One can move along, come closer, follow a body until it dies, and read what it is made of, how much it has eaten and what it
wants. *Meal*, *Hunter* and *Giant* look for one worth following, and so does a click on one of "the first of each" or on a branch
of the tree. The arrow keys, `+`, `-`, Escape and the space bar do what the mouse does.

## How it is drawn

`window.blood` hands the page plain numbers: `look` for everything there is to see, `one` for a single body. The page runs the sea
in a worker, so that it stays smooth however long a tick takes, and draws what lies between two ticks.

- **Each job has a shape and a colour**: a leaf, a disc with a mouth in it, a waving tail, a spike, a shield and an eye. A shader
  works out for each pixel how far it is from the edge, so shapes stay sharp however close one comes. All have about the area that
  their matter gives them. The colours were chosen to stay apart for people who see fewer of them, and leaves of one family share
  a shade of green.
- **Struts** join the cells of a body, dimmer than the cells. In the sea a cell divides in a single tick. The page lets the new
  one swell out of its mother and hang on her by a neck before it parts.
- **Eating**: a mouth opens when it is after something, and chews while it eats. Crumbs in the colour of the prey fly into it, and
  the prey turns pale and shrinks. The dead turn into brown scraps that sink and dissolve.
- **Specks** show how much matter is in the water, and drift with it.
- **The camera** begins close to the first cell and goes outward as life spreads, until somebody touches it.

A program that films the page sets `CLOCK` (milliseconds) and `MOMENT` (0 to 1 between two looks), and the page draws exactly
that.
