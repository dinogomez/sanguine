# Soma

A small pond for a close look. It begins with one cell. Cells can stay joined, joints can swing, and the water is thick, so a body
that bends in the right way swims. The name is Greek for body. This is the first of three steps, and only about moving: there is one
kind of food, and nobody eats anybody.

```bash
blood build --release examples/soma -o out/soma
out/soma 4 160000                       # pond 4: a table
out/soma 4 160000 without=muscles       # and then half of all bodies lose their muscles
out/soma 4 0:420:60:first 50000:450:46:swim | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 30 -i - -pix_fmt yuv420p out/soma.mp4
```

The rules stand at the top of [`pond.blood`](pond.blood), and what is inherited in [`genes.blood`](genes.blood).

## What evolves, and what is given

Given: that joints can swing at all, one after another and in one beat for the body, that cells can be drawn to food and to each
other, and what the water does. The first cell already has a beat and a delay from cell to cell, but no joint and no strength to
bend one.

Evolved: how many cells a body has, how they are arranged, how large they are, which joints bend and how far, the beat, and what
draws each cell.

## Do they swim, and does it matter?

160,000 ticks each. The numbers of the world were settled on ponds 1 to 8. Ponds 101 to 108 were run once, afterwards.
`Went` is how far a body goes in 100 ticks, on average. In the last columns a half of the bodies, drawn by lot, lost its muscles,
and all copies were exact from then on: how many there were of each half, and 4,000 ticks later.

| Pond | Bodies that bend | Cells | Went | With muscles | Without |
|---|---|---|---|---|---|
| 1 | 91 % | 9.1 | 4.9 | 123 → 239 | 154 → 12 |
| 2 | 6 % | 1.9 | 0.5 | 291 → 444 | 280 → 233 |
| 3 | 91 % | 5.7 | 4.3 | 135 → 262 | 140 → 18 |
| 4 | 92 % | 9.0 | 5.4 | 137 → 304 | 134 → 6 |
| 5 | 95 % | 8.3 | 5.5 | 90 → 142 | 85 → 13 |
| 6 | 4 % | 2.5 | 0.4 | 301 → 396 | 301 → 255 |
| 7 | 91 % | 7.2 | 3.5 | 138 → 278 | 150 → 40 |
| 8 | 88 % | 7.7 | 5.6 | 135 → 240 | 125 → 5 |
| 101 | 8 % | 2.1 | 0.6 | 303 → 250 | 306 → 328 |
| 102 | 5 % | 2.1 | 0.5 | 335 → 270 | 351 → 422 |
| 103 | 83 % | 7.6 | 6.6 | 122 → 217 | 108 → 13 |
| 104 | 1 % | 1.6 | 0.5 | 305 → 469 | 298 → 242 |
| 105 | 89 % | 6.2 | 5.5 | 109 → 204 | 111 → 4 |
| 106 | 4 % | 1.7 | 0.5 | 262 → 425 | 231 → 265 |
| 107 | 86 % | 7.6 | 4.2 | 190 → 374 | 175 → 29 |
| 108 | 90 % | 5.7 | 4.1 | 173 → 270 | 130 → 39 |

- **Swimming evolved in 10 of 16 ponds:** 6 of the 8 the numbers were settled on, and 4 of the 8 fresh ones. In the other six, bodies
  still crawled after 160,000 ticks. No pond died out.
- **Swimmers go about ten times as far as crawlers.**
- **Where bodies swim, muscles are why they live.** Without them their half shrank to between 4 and 30 % of what it was, and the other half
  grew. In the ponds of crawlers hardly anybody has muscles to lose, so there the two halves show what chance does: up to twice as
  many of one half as of the other.
- **Nearly all swimmers are built like worms.** Colours, lengths and beats differ, but side branches do not last. With one kind of
  food and one way to get it, there is one good answer.

## What went wrong on the way

Evolution found the mistakes in the physics before anybody else did. In the first version bodies swam that could not have: a stroke
and the same stroke back did not undo each other. Bodies could also pull themselves along by their own cells. A test now makes
random bodies by mistakes alone, and nobody without muscles, or in water that resists the same in all directions, may go anywhere.
