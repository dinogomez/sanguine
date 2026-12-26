# Soma

A small pond for a close look. It begins with one cell in dark water. Cells can stay joined, joints can swing, and a cell can be partly
leaf, partly mouth and partly nose or eye. Nobody is labelled a plant or an animal: what a body lives on is counted from what it ate. The name is Greek for
body. Moving, food and senses are in. Weapons and shells are not.

```bash
blood build --release examples/soma -o out/soma
out/soma 408 200000                                     # pond 408: a table
out/soma 408 200000 without=leaves without=nothing      # and then half of the bodies that have leaves lose them
out/soma 408 160000:300:30:leaf 199000:240:12:most | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 30 -i - -pix_fmt yuv420p out/soma.mp4
```

The rules stand at the top of [`pond.blood`](pond.blood), and what is inherited in [`genes.blood`](genes.blood).

## What evolves, and what is given

Given:

- What a joint, a leaf, a mouth, a gut and each sense organ can do, and what the water does. The first cell has a beat and a delay from cell
  to cell, but no joint, leaf, mouth or organ. A first cell that can bend is a tail.
- **Four senses.** A nose tells what flesh is made of, an eye how a cell looks, an ear who moves fast, an echo organ how large somebody is, but it
  can be heard itself. What a body does about it, whether it turns to it or away, is inherited and begins at nothing.
- **Any form.** A cell can bud one daughter, a pair or a fan of up to eight, in any direction. No form is favoured.
- **The stalk of a leaf is too tough to bite**, so a grazed plant grows again. Without this, grazers ate every plant and starved.
- **Nobody can be good at everything.** Muscle, leaf, mouth and sense organ share the room in a cell, half a leaf is worth less than half, and a gut
  that is good at plants is bad at meat.
- **One half of the pond stays dark, and there is no light at all for the first 40,000 ticks.** When light was there from the start, plants
  filled the pond before anybody could swim.
- **Living flesh smells of what it is made of**, so whoever is drawn to the remains of plants is drawn to plants too.
- **Close kin do not bite each other.** They know each other by a scent that is handed down. Without this the first mouth eats its own children.

Evolved: how many cells a body has and how they are arranged, how large they are, which joints bend, which cells are leaf or mouth, what
the gut is good at, and what draws each cell, which organs it has, and what it turns to or away from.

## How it is tested

This was settled before ponds 401 to 408 were run, once, for 200,000 ticks. All tuning was done on ponds 1 to 8. Three earlier runs were stopped
to change the rules: 101 to 104, where small biters drove out everybody else, 201 to 205, where plants drove out the biters, and 301 to 304,
because the genes still favoured straight bodies.

- **An organ pays** in a pond if those who keep it do better than those who lost it in at least 7 of 8 lots, and 1.25 times better in the middle one,
  with at least 20 bodies on each side. By chance alone about 1 in 30 would pass.
- **Bodies flee, or herd,** if noticing others changes how far apart they are. In copies of the pond nobody notices strangers with mouths (or strangers
  without, or kin) for 100 ticks. For bodies whose closest such neighbour was 3 to 15 away it counts as fleeing if noticing killers takes them apart by at
  least 0.10 of the way they went, and by 0.05 more than noticing the harmless. It counts as herding if noticing kin brings them closer by as much.
  Both the bodies compared must have gone 500 in all. Bodies with and without mouths are counted apart. This says nothing about tight clumps,
  and what chance alone would give is not known, so one or two ponds would prove little.

## What came of it

`Lives on` is how many of 100 bodies got more than half of their food from light / crumbs / remains and flesh of plants / of animals. `Bitten` is how
much of all that those alive at the end had eaten was bitten off. `Limbs` is how many have three ends or more. In the last columns: in how
many of 8 lots those who kept the organ did better, and how many times better in the middle one. Bold passes. A dash: fewer than 20 on a side.
`Nothing` shows what chance does.

| Pond | Bend | Cells | Lives on | Bitten | Killed | Limbs | Leaves | Mouths | Senses | Nothing |
|---|---|---|---|---|---|---|---|---|---|---|
| 401 | died out | | | | | | | | | |
| 402 | 14 % | 3.4 | 73 / 24 / 0 / 0 | 0 % | 1321 | 12 % | **8, 13.9** | - | 3, 0.7 | 5, 1.1 |
| 403 | 89 % | 10.3 | 0 / 81 / 0 / 19 | 15 % | 4783 | 11 % | - | 6, 6.9 | **8, 42.5** | 4, 1.2 |
| 404 | 3 % | 3.2 | 34 / 56 / 1 / 1 | 0 % | 704 | 5 % | **8, 6.3** | 3, 0.9 | 1, 0.5 | 3, 0.4 |
| 405 | 41 % | 3.3 | 49 / 43 / 2 / 1 | 0 % | 1047 | 6 % | **8, 4.0** | 0, 0.4 | - | 1, 0.9 |
| 406 | 2 % | 5.7 | 66 / 29 / 1 / 2 | 0 % | 1088 | 13 % | **8, 51.5** | 1, 0.9 | - | 4, 1.0 |
| 407 | 81 % | 9.4 | 0 / 95 / 0 / 4 | 2 % | 2897 | 10 % | - | 1, 0.5 | **8, 7.9** | 6, 1.6 |
| 408 | 89 % | 7.9 | 73 / 20 / 0 / 1 | 0 % | 994 | 80 % | **8, 17.4** | - | - | 4, 1.0 |

- **Senses pay in both ponds of swimmers.** Those who lost them all but vanished. They are noses, many small ones along the body. Eyes,
  ears and echo organs came up now and then and never spread.
- **Eating others still pays in none of these eight.** Pond 403 came close: 19 of 100 live on flesh, and 15 parts of 100 of all food was bitten
  off, five times more than ever before. In ponds 301 and 304, of the run that was stopped, mouths did pass.
- **No fleeing and no herding** in any pond. There is a sign of chasing instead: in pond 403 noticing strangers with mouths brought bodies with mouths
  closer, by 0.15 of the way they went, against 0.02 for harmless strangers. In ponds of plants noticing others keeps bodies apart, kin or not.
- **A pond is either swimmers or plants.** 403 and 407 have no plants at all, in the others hardly anybody hunts, so hunter and prey seldom meet.
- **Limbs came in pond 408**, where 80 of 100 bodies are stars and flowers. They are plants that drift. When half of them, drawn by lot, grew
  one daughter in place of each fan, those who kept their limbs did better in 6 of 8 lots, 1.3 times: a hint, not proof. Swimmers stayed worms.
  Of hand-made bodies the best with four limbs swims nearly as fast as a worm of 8 cells, but needs 17, and worms drove it out of every pond they shared.

## What went wrong on the way

Evolution found the mistakes in the physics before anybody else did. In the first version bodies swam that could not have: a stroke
and the same stroke back did not undo each other. Bodies could also pull themselves along by their own cells. A test now makes
random bodies by mistakes alone, and nobody without muscles, or in water that resists the same in all directions, may go anywhere.
