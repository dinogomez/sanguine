# A billion grains of sand

Pours sand into a glass cube of 1280³ cells, one grain to a cell, and films it.

```bash
blood build sand.main -o out/sand
out/sand 1280 1000000000 1920 1080 2 16 1500 |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 30 -i - -pix_fmt yuv420p sand.mp4
```

The arguments: cells along a side, grains, picture width and height, rays per pixel side, ticks per
picture, and the most ticks to wait for the sand to come to rest. `out/sand 256 5000000 640 360 1 16 500`
is a small one to try first.

## How it fits and why it is fast

- **3 bits per cell.** One says whether there is a grain, two hold its colour. The whole cube takes
  under a gigabyte, where positions and speeds as `f32` would take 24 GB.
- **256 cells at a time.** A grain falls into a hole, slides, or lets the slope behind it slump: each
  rule is a few AND, OR and shifts on a whole word of cells.
- **Resting sand is skipped.** A block that has not changed for a full round of directions, and whose
  neighbours have not, cannot change now.
- **Every grain counts.** The program counts the grains every 250 ticks and stops if one is missing.

## What it is not

Sand on a grid, not the physics of grains: there are no forces, no rolling, no friction you can set.
Slopes hold at 28 to 36 degrees because the rules say so. For bodies that push each other there is
`sanguine.Physics`, for thousands of them, not a billion.
