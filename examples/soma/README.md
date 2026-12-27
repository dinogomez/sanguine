# Soma

A pond seen from above. It begins with one cell at a warm vent in dark water, and nothing in it is labelled a plant, a grazer or a hunter: what a body
lives on is counted from what it ate. The name is Greek for body.

```bash
blood build --release examples/soma -o out/soma
out/soma 924 100000                                     # pond 924: a table, some minutes
out/soma 924 100000 without=senses                      # and then half of the bodies that have a nose or an eye lose it
out/soma 924 1000:240:4:all:100 95000:270:18:bite:2 | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 30 -i - -pix_fmt yuv420p out/soma.mp4
```

The ten rules stand at the top of [`pond.blood`](pond.blood), and what is inherited in [`genes.blood`](genes.blood).

## What is given, and what evolves

Given is the first cell, what each part of a cell can do, and what water, warmth and light do.

- **One base cell.** Every cell is the same cell, with a size and a share of five tools: maker, mouth, muscle, foot and sense organ. They compete for its room.
- **The first cell** is mostly maker, tuned to warmth and a little to light, with some foot. It has no mouth, no muscle and no sense organ, and there is nothing to eat.
- **Warmth is limited, light comes and goes.** Makers at a vent share what it gives. One half of the pond is bright by day.
- **A plain cell is blind.** It notices nothing, not even what it touches. A nose smells a few cells away, day and night. An eye sees twice as far, but only what
  stands in light. What a body does about it is inherited. A body that notices nothing creeps about by chance.
- **A hungry body loses its grip**, and the current takes it elsewhere. Without this all life clung to one vent, and died with it.
- **Remains rot.** Without this two thirds of all matter ended up lying about.
- **Close kin do not bite each other.** Otherwise the first mouth eats its own children.

Evolved: how many cells a body has, how they are arranged, how large they are and what each is for, light eating, biting, tails, limbs, organs, what draws a body
and what it flees, how much it saves, and how it wanders.

Written by hand is also what a mouth does: it bites whatever it touches that is no close kin, and where two mouths meet the larger one bites. What draws a body, what it flees and
what its gut is good for is inherited.

## How it is tested

The marks were written down and pushed before ponds 921 to 928 were run, once each, for 100,000 ticks (commit `39e352a`, `PROOF.md`). All tuning was done on other ponds. **One
mark of four was met.**

What the third mark counted turned out to be mostly no hunters. It took whoever lives on flesh that is no maker for one, but a third of a plant is no maker either: feet, and room for
stores. In ponds 921, 923, 924 and 925 those it counted took 75 to 96 % of their bites from plants, at looks with 20 or more of them, and 2 to 20 % from others that bite. They are plant
eaters with a gut for the third of a plant that grazers leave. Since then what counts is what the prey lives on. The numbers in the table are by the old count.

| | Mark | Came out |
|---|---|---|
| Life lasts | 7 of 8 ponds | **7**, met |
| 20 or more makers and 20 or more biters at once, at half of the looks in the second half | 6 of 8 | 5, missed |
| 20 or more hunters, by the old count, at half of the looks in the second half | 5 of 8 | 2, missed, and most were no hunters |
| One body of 10 has a nose or an eye at half of the looks in the second half, and whoever keeps it does better | 5 of 8 | 0, missed |

| Pond | First biters | First stalk eaters | Most of them | Of them at the end | Most biters | Live on warmth / light / bites | Cells | Organs kept: lots won, times |
|---|---|---|---|---|---|---|---|---|
| 921 | 20,000 | 25,000 | 257 | 10 | 793 | 11 / 81 / 3 % | 7.5 | 5, 1.2 |
| 922 | 10,000 | 30,000 | 51 | 6 | 627 | 8 / 84 / 5 % | 6.8 | 4, 1.0 |
| 923 | 10,000 | 25,000 | 61 | 3 | 476 | 66 / 24 / 5 % | 7.2 | 1, 0.8 |
| 924 | 15,000 | 40,000 | 87 | 62 | 531 | 24 / 69 / 4 % | 10.3 | 5, 1.5 |
| 925 | 15,000 | 35,000 | 72 | 0 | 318 | 8 / 81 / 6 % | 7.8 | 4, 1.0 |
| 926 | 10,000 | 35,000 | 24 | 4 | 388 | 25 / 72 / 1 % | 13.8 | 1, 0.9 |
| 927 | 15,000 | never | 6 | 0 | 189 | 46 / 48 / 1 % | 5.6 | 2, 0.8 |
| 928 | died out before tick 5,000 | | | | | | | |

`First` is the first look, one every 5,000 ticks, with 20 or more of them. Stalk eaters at the end, shares and cells are averages of the last five looks. For the last column half of those
with an organ lose it, drawn by lot, in eight copies of the pond, and 4,000 ticks later the two halves are counted: in how many of the 8 lots those who kept it did better, and how
many times better in the middle one.

- **From one cell to many** wherever life lasted: a grown body has 5 to 14 cells in the end.
- **Two kinds of plant eaters.** Grazers with a gut for makers come first. In six of eight ponds others with a gut for the rest of the plant came after them, 20 or more at some look. Only in
  921 and 924 did they last through most of the second half, and in 924 nearly every biter was one of them in the end.
- **Hunters hardly show up.** By the new count, up to tick 40,000, pond 921 had 18 and 22 at two looks and few after that, and 925 had none; the others were not counted again. Why should
  anybody hunt: plants are many, stand still, and can be eaten with a gut for flesh too.
- **Senses do not spread.** Never more than 7 of 100 bodies had one. Biters with a tail, a nose and a large mouth put in by hand did better with the
  nose in 7 and 8 of 8 lots in two ponds, but not in two others.
- **No fleeing and no herding.** Almost nobody has an organ to do it with.

Under the laws before these, in ponds 601 to 608 (commit `80813f4`), limbs were of use in 8 of 8 ponds, grazers stayed in 7, and there were no hunters either.

## What was tried and dropped

- **A tough stalk that no mouth could bite.** It was meant to save plants from grazers, and starved the grazers instead. In ponds 504 and 505 makers and
  biters were there together at 1 of the last 10 looks with it, and at 9 and 10 without.
- **Swallowing small prey whole.** Fewer hunters came with it, not more.
- **A mouth that bites only cells smaller than its own.** Hunters put in by hand did well with it, but never more than a few evolved in four ponds.
- **More creeping, closer kin that may be bitten.** Plants wandered off their vents, or ponds nearly died out.
- **A pond a quarter as large.** Grazers strip the plants around them and starve. In a small pond that happens everywhere at once.
- **Crumbs that well up from the ground.** With them hardly anybody needed to bite.
- **Hearing, echo, oxygen, spikes, shells.** The first two never spread, and the others wait until hunters last.

## What went wrong on the way

Evolution finds mistakes in the physics before anybody else does. In the first version bodies swam that could not have: a stroke and the same stroke back did not undo each
other. Bodies could also pull themselves along by their own cells. A test now makes random bodies by mistakes alone, and nobody without muscles, or in water that resists the
same in all directions, may go anywhere. Another found that a body with only an eye saw what it touched, even in the dark.

A first try at hunters, ponds 901 to 904, failed outright: never more than one. What had looked like hunters were grazers that bit each other. Three things that stood in the way were changed.
Prey with a mouth bit back, and killed most hunters within 100 ticks. A gut half for plants and half for flesh had half of both, and stored food needed no gut at all, so nobody gained by a
gut for flesh. And a mistake hit the gut so seldom that no pond got there. Noses were hidden by faults of their own: they were tiny in a small cell, a faint smell slowed a body down,
and a mouth smelled of nothing.

The second try, with hunters in six of eight ponds, looked like a success until a film showed the hunters lined up along a mat of plants, biting it.
