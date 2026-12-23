# Primordia

A black cube of water with light from above and loose matter in it. Nothing in it lives at first. Then
something does, and it takes on forms: branching bodies of balls, boxes, cones and plates, stuck to each
other as their genes say.

```bash
blood build --release examples/primordia -o out/primordia
out/primordia 1 20000 now.world kinds.png     # world 1 for 20,000 ticks: a line every 1,000, a save, a picture
out/primordia now.world 1000 now.ark          # on from there, and the living alone, for examples/window
```

To film it (see `film.blood` for the other shots):

```bash
out/primordia film now.world 1280 720 lapse:600/2 near:5/30/1 |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 1280x720 -r 30 -i - -pix_fmt yuv420p primordia.mp4
```

Without arguments the program speaks the protocol of `serve`. An agent can look at everything, and let go of
a creature of its own making: 216 genes and a place.

## What is put in

- **Eight tissues**, each of which does one thing: leaves catch light, roots draw in matter, mouths bite,
  muscles beat, shells are hard, spines tear off mouths, feelers notice from farther away, fat holds energy.
- **Four shapes**, which differ in surface, in how they push water, and in how sharp they are.
- **Matter is finite.** A piece takes its matter out of the water and gives it back when it rots. Energy comes in
  as light and leaves as heat. Being alive costs some, moving costs more, and who has none left dies.
- **Water resists.** Every piece is dragged by it, more across than along. Nothing else moves anyone: whoever
  swims does so because its body, beating as its genes say, pushes water back.
- **A gut** is good for what is one step below it. Light is at the bottom.
- **Drawn and driven.** 64 genes say which tissue is drawn to which other tissue nearby, or driven from it.
- **Children are copies with mistakes**, and now and then random genes come together by chance.

## What is not

No plant, grazer or hunter, no species, no fitness, no goal. `Life.diet` and `Kind` write down what happened, for
the log and the film. No law reads them.

The numbers in the laws are another matter. They were tried out over some forty versions until worlds came
about in which much happens. With a hungrier heart hunters die out, even if they are put in by hand; with weaker
light nobody large can live. So these worlds show what such laws can lead to, not what they must lead to.
The time scale is chosen too: a tick, in which the fastest muscles beat eight times, is
taken for 10,000 years.

## What came out

Two worlds, seeds 1 and 2, ran for 100,000 ticks, a billion years, with about 20,000 creatures alive.

- **Plants took to armour.** Shell was hardly 1 % of their pieces after 5,000 ticks and 60 % after 20,000 in world 1.
  In world 2 it was about half, and near the end spines took the place of some of it. Bodies grew from under 2 pieces to about 4, the largest to 160.
- **Hunters came last.** World 1 had 19 creatures who lived on animals at tick 30,000, 265 at 80,000 and 204 at
  the end. Grazers fell from 2,402 at tick 5,000 to 539 at 80,000, and were 704 at the end.
- **Swimming came about in world 1 and not in world 2.** World 1 has grazers, hunters and scavengers that swim. Its
  hunters are eels of 14 pieces: jaws at both ends, muscle between. In world 2 hunters were more numerous, up to 499,
  and simply drifted.
- **An arms race, as far as a test shows it.** Plants and grazers of different times were put together for 200 ticks,
  without mutation, four times each. This is the energy the grazers still alive had eaten, in millions:

| plants of tick | grazers of tick | world 1 | world 2 |
|---:|---:|---:|---:|
| 3,000 | 6,000 | 100 | 4.5 |
| 3,000 | 30,000 | 162 | 8.3 |
| 30,000 | 6,000 | 3.6 | 1.4 |
| 30,000 | 30,000 | 9.8 | 4.1 |

Later plants are much harder to eat, and later grazers are better at eating both. The single runs differ a lot, in world 2
more than sixfold. Two worlds are few, too: a third may go another way.

## What is checked

Matter and energy are counted down to the last unit. The same seed gives the same world, bit for bit, on any
number of threads, on one without a thread pool, and from a save. A wave along a thread of muscles swims, a mere
flapping does not. Damaged arks are refused. Each of these tests was seen to fail with a bug planted for it.
