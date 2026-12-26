# Soma

A small pond for a close look. It begins with one cell in dark water. Cells can stay joined, joints can swing, and a cell can be partly
leaf and partly mouth. Nobody is labelled a plant or an animal: what a body lives on is counted from what it ate. The name is Greek for
body. This is the second of three steps: moving, then food. Weapons, shells and better senses are for the third.

```bash
blood build --release examples/soma -o out/soma
out/soma 8 200000                                       # pond 8: a table
out/soma 8 200000 without=leaves without=nothing        # and then half of the bodies that have leaves lose them
out/soma 8 90000:300:24:leaf 185000:450:26:bite | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 30 -i - -pix_fmt yuv420p out/soma.mp4
```

The rules stand at the top of [`pond.blood`](pond.blood), and what is inherited in [`genes.blood`](genes.blood).

## What evolves, and what is given

Given:

- What a joint, a leaf, a mouth and a gut can do, and what the water does. The first cell has a beat and a delay from cell to cell, but no
  joint, leaf or mouth.
- **Nobody can be good at everything.** Muscle, leaf and mouth share the room in a cell, half a leaf is worth less than half, and a gut
  that is good at plants is bad at meat.
- **One half of the pond stays dark, and there is no light at all for the first 40,000 ticks.** When light was there from the start, plants
  filled the pond before anybody could swim.
- **Living flesh smells of what it is made of**, so whoever is drawn to the remains of plants is drawn to plants too.
- **Close kin do not bite each other.** They know each other by a scent that is handed down. Without this the first mouth eats its own children.

Evolved: how many cells a body has and how they are arranged, how large they are, which joints bend, which cells are leaf or mouth, what
the gut is good at, and what draws each cell.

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

200,000 ticks each. The numbers of the world were settled while looking at ponds 1 to 7. Ponds 8 to 12 were run once, afterwards.
`Lives on` is how many of 100 bodies got more than half of their food from light / crumbs / remains and flesh of plants / of animals. In the last
columns a half of the bodies that have the organ, drawn by lot, lost it: how many kept it, and how many of those were there 4,000 ticks
later, then the same for those who lost it. `Nothing` is the same lot without a loss, and shows what chance does.

| Pond | Bend | Cells | Lives on | Killed | Leaves | Muscles | Mouths | Nothing |
|---|---|---|---|---|---|---|---|---|
| 1 | 95 % | 7.8 | 1 / 97 / 0 / 3 | 3482 | 4 → 1, 1 → 0 | 96 → 163, 68 → 1 | 101 → 75, 71 → 81 | 102 → 80, 71 → 90 |
| 2 | 0 % | 4.5 | 72 / 23 / 1 / 0 | 246 | 147 → 255, 129 → 33 | 2 → 1, 2 → 1 | 94 → 96, 70 → 85 | 147 → 158, 130 → 129 |
| 3 | 22 % | 9.3 | 77 / 19 / 1 / 0 | 1271 | 123 → 223, 135 → 50 | 34 → 19, 23 → 17 | 3 → 1, 8 → 23 | 123 → 134, 135 → 130 |
| 4 | died out before tick 40,000 | | | | | | | |
| 5 | 3 % | 2.9 | 55 / 37 / 1 / 1 | 2296 | 204 → 312, 165 → 47 | 94 → 79, 84 → 81 | 205 → 243, 167 → 180 | 206 → 145, 169 → 198 |
| 6 | 1 % | 2.9 | 61 / 31 / 2 / 0 | 3348 | 231 → 391, 234 → 136 | 49 → 35, 35 → 53 | 69 → 145, 60 → 54 | 232 → 244, 238 → 224 |
| 7 | 29 % | 3.0 | 73 / 23 / 1 / 1 | 2825 | 199 → 354, 208 → 7 | 129 → 254, 132 → 94 | 214 → 229, 218 → 198 | 242 → 226, 245 → 245 |
| 8 | 13 % | 7.6 | 79 / 14 / 4 / 1 | 540 | 271 → 531, 264 → 32 | 36 → 87, 44 → 2 | 45 → 80, 47 → 11 | 278 → 258, 269 → 223 |
| 9 | 1 % | 4.0 | 69 / 27 / 1 / 1 | 945 | 144 → 262, 151 → 12 | 2 → 1, 4 → 3 | 140 → 108, 143 → 189 | 164 → 185, 172 → 128 |
| 10 | 0 % | 3.0 | 73 / 19 / 1 / 1 | 1812 | 229 → 350, 228 → 37 | 7 → 4, 5 → 11 | 233 → 277, 230 → 211 | 237 → 200, 236 → 320 |
| 11 | 1 % | 2.4 | 71 / 25 / 1 / 0 | 1603 | 291 → 415, 294 → 148 | 115 → 154, 105 → 135 | 283 → 289, 289 → 326 | 292 → 354, 294 → 291 |
| 12 | died out before tick 30,000 | | | | | | | |

- **Plants evolved in 9 of 12 ponds, and leaves are why they live.** Those who lost them became fewer in all nine, those who kept them more.
- **Two ponds died out** while they still consisted of a few small bodies. Pond 1 never got plants, and is full of swimmers.
- **Swimmers live beside plants in ponds 3, 7 and 8.** In 7 and 8 those who lost their muscles fell behind. Swimmers alone fill pond 1. In the
  other six hardly anybody bends.
- **Mouths evolve almost everywhere, but they clearly pay only in pond 8**, and perhaps in 6. Elsewhere the difference is no larger than chance.
- **There are no true plant-eaters or hunters yet.** At most 4 of 100 bodies live mainly on plants and 3 on meat, and that counts what they
  find dead. Of all that those alive at the end of ponds 7 to 11 had eaten, 3 parts of
  100 at most were bitten off.
- **Shapes differ more than with one kind of food.** Pond 8 alone has large lobed plants, rods, small three-cornered ones, and worms with and
  without teeth.

With one kind of food only, swimming evolved in 10 of 16 ponds, and nearly all were built like worms (commit 02320f6).

## What went wrong on the way

Evolution found the mistakes in the physics before anybody else did. In the first version bodies swam that could not have: a stroke
and the same stroke back did not undo each other. Bodies could also pull themselves along by their own cells. A test now makes
random bodies by mistakes alone, and nobody without muscles, or in water that resists the same in all directions, may go anywhere.
