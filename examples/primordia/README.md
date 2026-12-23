# Primordia

A glass cube of 128³ cells with rock, water, light and loose matter in it. Nothing in it lives at first.
Then something does, and it evolves.

```bash
blood build primordia.main -o out/primordia
out/primordia 3 100000                       # world 3 for 100,000 ticks, one line for every 10,000
```

To film it, write down looks of the world and draw them:

```bash
out/primordia 3 100000/200 | gzip > looks.gz
gunzip -c looks.gz | out/primordia film 1920 1080 1 0 |
  ffmpeg -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 30 -i - -pix_fmt yuv420p primordia.mp4
```

An agent can live in it too: without arguments the program speaks the protocol of `serve`. The player's one
power is to drop a rock.

## The laws

There is no plant, no predator and no fitness in the code. There is this:

- **Matter is finite.** A cell of a body takes one piece of it out of the ground and gives it back when it
  crumbles. Nothing makes or destroys any.
- **Energy comes in as light and as hot water, and leaves as heat.** Being alive costs some in every tick,
  growing and moving cost more. Who has none left dies.
- **One law of feeding.** A mouth takes in what touches it, in proportion to how well its colour fits the
  creature's taste. Light has a colour, so have hot springs, the dead and the living. What we call a plant is
  a creature whose taste is the colour of light.
- **Colour is flavour.** What makes you taste like nothing to one neighbour makes you food for another.
- **Oxygen.** Living on light sets it free. The iron in the rocks takes it all for a long time; after that it
  stays, and only with it is it worth while to eat others.
- **Children are copies with mistakes.** A genome is a body plan of up to 21 cells (mouth, muscle, shell,
  eye, fat), two colours and a temperament. Now and then a gene changes, or a limb is doubled or lost.
- **Life starts by chance.** Where much loose matter lies about in the sea, random genomes come together. Most
  die at once. When life has used the matter up, this stops by itself.
- **The ground does not hold still.** Continents rise and sink, springs open and cool, and now and then a rock
  falls from the sky and its dust hides the sun.

`Life.diet` and `Kind` only write down what happened, for the log and the film. No law reads them.

## What is checked

Matter and energy are counted at every line of the log, down to the last unit, and the program stops if one
is missing. The same seed gives the same world, bit for bit, also from a saved one.
