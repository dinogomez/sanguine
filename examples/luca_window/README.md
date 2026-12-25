# Luca in a browser

The same sea as `examples/luca`, bit for bit, compiled to WebAssembly and drawn with WebGL 2. One file, no server, nothing loaded
from anywhere.

```bash
blood build --release --lto full examples/luca -o out/luca
out/luca 5 30000 after-30000-ticks.sea
out/luca after-30000-ticks.sea 30000 after-60000-ticks.sea
examples/luca_window/build.sh after-*.sea    # makes out/luca.html
```

WebAssembly needs a clang as new as Blood's own; `BLOOD_CC` says where one is, if the system's is older. The page begins with the
first cell of sea 5, and offers the later ages that `build.sh` was given, under the names of their files.

One can move along, come closer, follow a body until it dies, and read what it is made of, how much it has eaten and what it
wants. *Meal* and *Giant* look for one worth following, and so does a click on a branch of the tree. The arrow keys, `+`, `-`,
Escape and the space bar do what the mouse does.

The table *Needs, and what answers them* shows each problem that the sea sets, and below it who answers it: since when, how many
bodies, and how that went over time. A click on an answer follows one such body and lights up all others. Three needs have a
switch. It tells most at the very beginning of a sea, where the answer then stays rare. In an old sea what everybody has
inherited stays for a long time after its use is gone.

## How it is drawn

`window.blood` hands the page plain numbers: `look` for everything there is to see, `one` for a single body. The page runs the sea
in a worker, so that it stays smooth however long a tick takes, and draws what lies between two looks.

- **Each job has a shape and a colour**: a leaf, a disc with a mouth in it, a waving tail, a spike, a shield, an eye, a mould
  with five lobes, a sucker with two horns, and a feathery plume. Who sleeps is only an outline. A shader works out for each
  pixel how far it is from the edge, so shapes stay sharp however close one comes. All have about the area that their matter
  gives them. The colours were chosen to stay apart for people who see fewer of them.
- **Struts** join the cells of a body, dimmer than the cells. In the sea a cell divides in a single tick. The page lets the new
  one swell out of its mother and hang on her by a neck before it parts.
- **Eating**: a mouth opens when it is after something, and chews while it eats. Crumbs in the colour of the prey fly into it, and
  the prey turns pale and shrinks. The dead turn into brown scraps that sink and clump.
- **Specks** show how much matter is in the water, and drift with it. The water is lighter where the sun is, and glows red at the
  vents.
- **From afar** a body is a dot in the colour of what most feeding cells of its branch do, so one can see from above who lives
  where.
- **The camera** begins close to the first cell and goes outward as life spreads, until somebody touches it.

A program that films the page sets `CLOCK` (milliseconds) and `MOMENT` (0 to 1 between two looks), and the page draws exactly
that.
