# Luca

A flat sea that begins with one living cell. Nothing is ever put in after that: every other cell comes of a division. Now and then
a copy goes wrong, and over time there are chains of leaves, creeping mouths, swimming hunters, plants with spikes and plants with
shells. The name is that of the last universal common ancestor, which all life on Earth shares.

```bash
blood build --release --lto full examples/luca -o out/luca
out/luca 58 60000 one.sea story.csv    # sea 58: a line every 512 ticks, then two files
out/luca one.sea 1000                  # on from there
```

A `.sea` file is the whole sea, to the bit, and `examples/luca_window` shows it. The table in the `.csv` says what lived when. The
sea has a surface and a bottom, but no walls: whoever leaves on one side comes in on the other.

## The rules

1. **Leaves** take matter from the water around them, faster where there is light, and there is less light in the deep.
2. **Living costs.** Everybody gives matter back to the water all the time, the more the larger it is, and more for a mouth, an
   eye, and a tail that pushes. All matter is in the water, alive or dead, and there is always the same amount of it.
3. **Growing.** A cell that is nearly full buds what its genes ask for. Such a bud stays joined by a strut, and grows anew if it
   is lost.
4. **Being born.** A cell that is full and lacks nothing sets a cell free, which begins a new life with a copy of the genes. In
   one copy of five there is a mistake, or a few. Every mistake also changes the scent a little.
5. **Eating.** A mouth eats what is in front of it: the dead, and strangers, which is who smells different enough. It eats best
   what is small beside it: of a whole body six times as heavy as the mouth it gets half as much. Nine tenths of a bite go to the
   eater, the rest into the water. Whoever is full, or has just been hurt, lets go, and of two mouths that could bite each other only the larger does.
6. **Defence.** A spike wounds every strange mouth that comes near. The more of a body is shell, the harder it is to bite and to
   wound.
7. **Moving.** The water turns in slow eddies, and carries everybody along. A mouth that begins a body creeps, and tails push
   hard. A body turns to where its genes say: to light, to water rich in matter, to food, to its own kin or away from whoever
   could eat it, or the other way round. The first cell wants nothing. Eyes see farther.
8. **Dying.** A cell that has lost two thirds of the most it had since it last budded dies, and one in 4,000 dies in each tick
   just so. The buds of a dead cell are on their own. The dead sink, dissolve, and are water again.

What is given is these rules, the six jobs that a cell can have (leaf, mouth, tail, spike, shell, eye), and how genes describe a
body. Two choices help: a mistake that makes a mouth also makes the body want food, and the numbers were tuned by hand until
eaters neither died out nor ate everything. Who eats whom, which bodies there are, who flees, who hunts and who grows spikes is
not given.

## Genes

A genome is 103 bytes. It has eight rows, one for each kind of cell, and a body begins with one of the first kind. A row says what
job that kind has, how large it gets, how much it gives to a bud, how long its struts are, whether it can set cells free, and two
sets of buds: how many (one, a mirrored pair, or three to five around), of which kind, and where. Kinds bud only themselves, so
many times in a row, and later ones, so every body is finished some time. Seven more genes say what the body wants, how it smells,
and how strange somebody has to smell to be food.

A mistake can change a number, turn a cell into something else, take a limb away, or add one: more of the same in a row, or a copy
of a kind that becomes something new.

A branch of the tree begins when a mistake gives a body another way of living: another set of jobs, or several leaves in place of
one. Branches that never had 12 bodies at a time are forgotten once they are gone, unless others came from them.

## How it pans out

Fifteen seas, seeds 1 to 12, 45, 58 and 98, each 60,000 ticks long. This is what share of all bodies lived how, on average. It goes
by what their genes build when they are grown up: the young have not grown it all yet, and some have lost a part.

| tick | cells | single leaves | chains of leaves | armed plants | swimming plants | plants that eat | creeping mouths | swimming hunters |
|---|---|---|---|---|---|---|---|---|
| 5,000 | 4,800 | 53 % | 18 % | 2 % | 10 % | 3 % | 11 % | 2 % |
| 10,000 | 5,000 | 48 % | 21 % | 3 % | 3 % | 6 % | 14 % | 5 % |
| 20,000 | 5,500 | 42 % | 28 % | 5 % | 1 % | 5 % | 5 % | 13 % |
| 40,000 | 7,200 | 31 % | 33 % | 14 % | 1 % | 7 % | 2 % | 11 % |
| 60,000 | 9,300 | 21 % | 37 % | 25 % | 1 % | 8 % | 1 % | 7 % |

So first come mouths that creep, then hunters that swim and push them out, and then plants with spikes and shells, after which there
are fewer hunters again. Being eaten is what most die of, 57 in 100. The heaviest body weighs hundreds of times as much as the
lightest. No two seas are alike: in 13 of the 15 more than 3 in 100 bodies were swimming hunters from tick 15,000 on, in the other
two fewer. Eyes do not last, probably because in so full a sea nobody has to look far for food.

A sea of 9,000 cells takes about 3 ms for a tick on one core of a small server, and it gives the same bits in a browser.

## Where the rules come from

- That cells which do not part after dividing are enough to begin with bodies: snowflake yeast, [Ratcliff and others
  2012](https://pmc.ncbi.nlm.nih.gov/articles/PMC3277146/).
- That eaters keep variety, because they thin out whatever is common: Tierra, which also began with one ancestor, [Ray
  1991](https://tomray.me/pubs/alife2/Ray1991AnApproachToTheSynthesisOfLife.pdf).
- Shapes with one job each on a black sea: [The Life Engine](https://github.com/MaxRobinsonTheGreat/LifeEngine). Its bodies stand
  on a grid.
- That bodies are branching trees of cells, in which one lost cell sets free all that hung on it: yeast again, [Jacobeen and
  others 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC6853058/).
- That one ancestor can split into small and large ones that live side by side, if each does better while it is rare: [Pineau and
  others 2024](https://pmc.ncbi.nlm.nih.gov/articles/PMC11090753/).

## Files

`life.blood` has the rules, `genome.blood` what genes say and how copies go wrong, `tree.blood` who comes from whom, `ark.blood`
files, and `main.blood` the program. `life_tests.blood` checks that matter adds up, that the same seed gives the same history,
that the fast search for neighbours finds what a slow one finds, each rule on its own, and that broken files are refused.
