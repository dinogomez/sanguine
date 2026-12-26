# Soma

A pond seen from above. It begins with one cell at a warm vent in dark water, and nothing in it is labelled a plant, a grazer or a hunter: what a body
lives on is counted from what it ate. The name is Greek for body.

```bash
blood build --release examples/soma -o out/soma
out/soma 601 100000                                     # pond 601: a table, some minutes
out/soma 601 100000 without=limbs without=nothing       # and then half of the bodies that have limbs lose them
out/soma 601 1000:240:4:all:100 25000:240:16:bite:2 | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 30 -i - -pix_fmt yuv420p out/soma.mp4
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

## How it is tested

The marks were written down and pushed before ponds 601 to 608 were run, once each, for 100,000 ticks (commit `80813f4`, `PROOF.md`). All tuning was done on other ponds.

| | Mark | Came out |
|---|---|---|
| Life lasts | 7 of 8 ponds | **8** |
| 20 or more makers and 20 or more biters at once, at half of the looks in the second half | 6 of 8 | **7** |
| 20 or more bodies live on light at some time | 6 of 8 | **8** |
| A grown body has 4 cells or more on average, at the end | 6 of 8 | **8** |

And what is of use at the end? Half of those who have something lose it, drawn by lot, in eight copies of the pond, and 4,000 ticks later the two halves are counted. It
passes in a pond if those who kept it do better in 7 of 8 lots, and 1.25 times better in the middle one.

| Pond | First light eaters | First biters | Live on warmth / light / bites | Cells | Most biters | Makers with a mouth | Limbs | Mouths of makers | Nothing |
|---|---|---|---|---|---|---|---|---|---|
| 601 | 10,000 | 10,000 | 2 / 93 / 1 % | 8.4 | 247 | 94 % | **8, 11.5** | 0, 0.5 | 1, 1.0 |
| 602 | 25,000 | 10,000 | 19 / 78 / 1 % | 7.8 | 100 | 99 % | **8, 12.8** | 0, 0.6 | 4, 1.0 |
| 603 | 20,000 | 10,000 | 32 / 56 / 5 % | 8.9 | 154 | 82 % | **8, 4.2** | 0, 0.7 | 6, 1.1 |
| 604 | 25,000 | 55,000 | 8 / 88 / 2 % | 8.1 | 77 | 79 % | **8, 1.7** | **8, 1.5** | 2, 1.0 |
| 605 | 25,000 | 30,000 | 20 / 72 / 4 % | 6.0 | 201 | 41 % | **8, 2.9** | 0, 0.5 | 2, 0.9 |
| 606 | 60,000 | 75,000 | 22 / 69 / 2 % | 9.7 | 49 | 11 % | **8, 8.5** | 1, 0.7 | 5, 1.0 |
| 607 | 30,000 | 35,000 | 1 / 94 / 2 % | 22.4 | 56 | 100 % | **8, 4.7** | 0, 0.9 | 7, 1.1 |
| 608 | 10,000 | 10,000 | 25 / 68 / 3 % | 13.7 | 177 | 17 % | **8, 7.6** | 5, 1.1 | 2, 0.9 |

`First` is the first look, one every 5,000 ticks, with 20 or more of them. Shares, cells and mouths are averages of the last five looks. In the last three columns: in how many of 8 lots
those who kept it did better, and how many times better in the middle one.

- **From one cell to many, every time.** Rings and stars of makers win everywhere, and whoever is made to grow a chain instead does much worse. That test does not tell
  the form from the size: a body without its ring is smaller too.
- **Grazers come by themselves**, and stay. They are mostly single cells with a mouth and a foot, which eat their way into a mat of plants from its rim. They come in booms:
  most are there soon after they first appear, later 1 to 5 of 100 bodies.
- **Plants with mouths are a riddle.** In 604 and 607 hardly any maker had a mouth until biters came, and nearly all had one soon after. In pond 505 such plants killed most of 60
  grazers put among them within 100 ticks, and without their mouths the same 60 became 1,141. That looks like defence. But in 606 the mouths came first, at the end plants that
  lose theirs do better in six of eight ponds, and where all plants lost them grazers were more only in one of four copies (602, 603). So why these mouths spread is not known.
- **Hunters stay rare**: never more than a few of 100 live on flesh that is not maker.
- **Senses do not pay yet.** Only in 608 did noses spread, to 27 of 100 bodies, and there whoever lost them did just as well (1 of 8 lots, 0.9 times). In 601 small biters with noses came
  up around tick 26,000 and were gone again by the end. Grazers here are slow and sit in their food, so there is little to look for.
- **No fleeing and no herding.** Almost nobody has an organ to do it with.

## What was tried and dropped

- **A tough stalk that no mouth could bite.** It was meant to save plants from grazers, and starved the grazers instead. In ponds 504 and 505 makers and
  biters were there together at 1 of the last 10 looks with it, and at 9 and 10 without.
- **A pond a quarter as large.** Grazers strip the plants around them and starve. In a small pond that happens everywhere at once.
- **Crumbs that well up from the ground.** With them hardly anybody needed to bite.
- **Hearing, echo, oxygen, spikes, shells.** The first two never spread, and the others wait until hunters last.

## What went wrong on the way

Evolution finds mistakes in the physics before anybody else does. In the first version bodies swam that could not have: a stroke and the same stroke back did not undo each
other. Bodies could also pull themselves along by their own cells. A test now makes random bodies by mistakes alone, and nobody without muscles, or in water that resists the
same in all directions, may go anywhere. Another found that a body with only an eye saw what it touched, even in the dark.
