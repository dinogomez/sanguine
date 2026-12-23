# Primordia

A black cube of water with light from above and loose matter in it. Nothing in it lives at first. Then
something does, and it takes on forms: branching bodies of balls, boxes, cones and plates, stuck to each
other as their genes say. Some come to swim, and learn in their own lives how to steer the body they got.

```bash
blood build --release examples/primordia -o out/primordia
out/primordia 1 20000 now.world kinds.png     # world 1 for 20,000 ticks: a line every 1,000, a save, a picture
out/primordia now.world 1000 now.ark          # on from there, and the living alone, for examples/window
```

The good pictures are in `examples/window`, which needs a graphics card. The engine can film a world without one,
more plainly (see `film.blood` for the other shots):

```bash
out/primordia film now.world 1280 720 lapse:600/2 near:5/30/1 |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 1280x720 -r 30 -i - -pix_fmt yuv420p primordia.mp4
```

Without arguments the program speaks the protocol of `serve`. An agent can look at everything, and let go of
a creature of its own making: 238 genes and a place. One that changes a body or the water with `set` has to leave
them consistent, or the program ends: see `sound` in census.blood.

## What is put in

- **Eight tissues**, each of which does one thing: leaves catch light, roots draw in matter, mouths bite,
  muscles beat, shells are hard, spines tear off mouths, feelers notice from farther away, fat holds energy.
- **Four shapes**, which differ in surface, in how they push water, and in how sharp they are.
- **Matter is finite.** A piece takes its matter out of the water and gives it back when it rots. Energy comes in
  as light and leaves as heat. Being alive costs some, moving costs more, and who has none left dies.
- **Water resists.** Every piece is dragged by it, more across than along. Nothing else moves or turns anyone:
  whoever swims does so because its body, beating as its genes say, pushes water back, and whoever turns does so
  because it holds itself bent while it beats.
- **A gut** is good for what is one step below it. Light is at the bottom.
- **Wishes.** 64 genes say which tissue is drawn to which other tissue nearby, or driven from it. That is all a
  creature wants. Another gene says how long it holds on to a wish.
- **Trying.** A swimmer feels on which side of its course its wish is, and bends. Which way to bend for that it has
  from its genes, which know nothing of its body. So at every tick it bends a little differently too, and if it went
  straighter to its wish right after that, it does more of it the next time it feels the same. How much it tries, and
  how much it keeps, are genes: it can be born unable to learn. See `Mind.decide` in `nerves.blood`.
- **Children are copies with mistakes**, and now and then random genes come together by chance. What a parent
  has learnt dies with it.

## What is not

No plant, grazer or hunter, no species, no fitness, no goal. `Life.diet` and `Kind` write down what happened, for
the log and the film. No law reads them.

The numbers in the laws are another matter. They were tried out over some fifty versions until worlds came
about in which much happens. So these worlds show what such laws can lead to, not what they must lead to.
The time scale is chosen too: a tick, in which the fastest muscles beat twice, is taken for 2,500 years.

## What came out

**They learn to steer.** In a world with 2,127 swimmers half of all were made unable to learn, by lot, and that twice
over. All who were born there and lived to be 1,200 ticks old were followed from their birth. How straight they went to what they
wanted, in their first and in their last 100 ticks (1 is straight there, -1 straight away from it):

| How its genes bend it | can learn | cannot |
|---|---|---|
| the wrong way round (1,549 swimmers) | -0.13, then 0.59 | -0.19, then -0.62 |
| poorly (296) | -0.09, then 0.35 | -0.07, then -0.19 |

Eleven of their bodies were put into a tank with one bit of food at a time, bent the wrong way round, three times each.
None ever found any if it could not learn. If it could, it found 5.2 bits in 2,400 ticks on average, from 0 to 40, and
none in 10 of the 33 tries: many end up circling their food without reaching it.

**Evolution keeps learning only if they want the right thing.** The swimmers of this world eat leaves, but their genes
draw them to mouths. In 6,000 ticks the share of those who can learn fell from 53 to 34 and 39 %. In copies of the same
two worlds in which everybody was drawn to leaves instead, it rose to 95 and 98 %.

**From nothing** plants spread within 5,000 ticks and grazers within 30,000. To swim is much rarer: three worlds
got to 60,000 ticks without it. The world in the film and on the page is the one that made it. It began with
nothing under laws that differ from these in two prices and a few mended faults. At 35,000 ticks it had one animal that
swam. From there it went on under the present laws: 2,100 swam at 40,000 ticks, 1,000 at 60,000.

All this was measured with throwaway programs that are not in this repository.

## What is checked

Matter and energy are counted down to the last unit. The same seed gives the same world, bit for bit, on any
number of threads, on one without a thread pool, and from a save. A wave along a thread of muscles swims, a mere
flapping does not, whatever its genes, and wishing without muscles moves nobody. Limbs in pairs are each other's
mirror image. A swimmer born wired the wrong way round swims away from what it wants all its life if it cannot learn,
and towards it if it can, even if what it wants jumps about. An ark keeps what everybody has learnt. One with any number
past its limit is refused, and one filled to the limit does no harm. 32 bugs were planted in a copy, and the tests saw
each of them.
