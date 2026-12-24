# Thalassa

A sea of 96,000 particles of thousands of sizes. Most are dust. Some are cells of bodies that grow, swim, feed, bite,
learn, breed and die. What they look like, which organs they have and how many species there are is nowhere written down.

```bash
blood build --release examples/thalassa -o out/thalassa
out/thalassa 4 30000 one.sea story.csv one.rough    # sea 4, from nothing: a line every 1,000 ticks, then three files
out/thalassa one.sea 1000                           # on from there
```

A `.sea` file is the whole sea, to the bit, and a `.rough` one is for `examples/thalassa_window`, where one can watch it.
`bits=6` after the seed makes a sea half as wide. The sea has a ground and a surface, but no walls: whoever leaves on one
side comes in on the other.

## The rules

1. **Light.** Loose particles soak it up, and so do leaves. The more energy is in a particle, the larger it is.
2. **Food.** A gill takes hold of loose particles that touch it. A jaw takes hold of cells of other bodies, if they have
   the one scent that fits it. Neither can take hold of anything larger than itself.
3. **Growth.** What a body has caught becomes its next cell, where its genes say. It starts as a small copy of itself.
4. **Birth.** A body that is grown up and has as much energy as its genes ask for splits off a small one with a copy of
   them, often with mistakes.
5. **Death.** Every cell costs energy, and so does work. Without energy a body falls apart, and is dust again. No particle
   is ever made or lost.
6. **Movement.** Muscles only bend joints. The water resists what is moved sideways more than what is moved lengthwise,
   and all swimming is what comes of that. Nothing pushes a body to where it wants to go.
7. **Learning.** A body turns to what it wants: food, whoever smells like itself, smaller or larger strangers, light. Meals make it want
   more of the same, wounds less. A child inherits what its parent was born with, not what it learnt.

Pools of light wander, come and go, so there is no place where one can stay for good.

## Genes

A genome is 216 bytes: up to eight parts, and a few things about the whole. Each part says on which other part it grows and
where, how long, wide and thick it is, how many there are around it (one, a mirrored pair, a ring) and in a row, how large
its cells are, which of eight jobs they do inside and at the skin, and how it swings. The jobs are leaf, gill, jaw, muscle,
shell, spine, eye and fat.

Copying goes wrong in four ways: a gene changes a little, or altogether; a part is copied and is then free to become
something else; one is lost; or a new one is thrown together. The first bodies are thrown together by chance, and there are
new ones only while there is little life.

A species is a branch of the tree: everybody whose genes are close to those of its first. No rule reads it.

## How it pans out

Four seas from nothing, 100,000 ticks each: 30 to 45 minutes on one thread. `4 100000` makes the last one again, to the bit.

| at tick 10,000 and at tick 100,000 | sea 1 | sea 2 | sea 3 | sea 4 |
|---|---|---|---|---|
| living cells | 4,950 and 26,862 | 7,385 and 42,099 | 5,528 and 8,810 | 4,892 and 29,580 |
| bodies | 168 and 548 | 147 and 450 | 363 and 619 | 182 and 381 |
| size of the typical grown body, in cells 1 wide | 26 and 106 | 55 and 130 | 21 and 17 | 24 and 64 |
| cells that are muscle | 9% and 47% | 10% and 34% | 0% and 0% | 3% and 19% |
| how far the typical body gets in 1,000 ticks, in cells | 2 and 113 | 6 and 14 | 3 and 3 | 2 and 7 |
| first bodies that everybody alive comes from | 82 and 1 | 12 and 1 | 5 and 1 | 37 and 2 |
| species of 50 cells or more | 29 and 29 | 18 and 48 | 12 and 19 | 25 and 41 |

Sea 1 is full of thin, fast swimmers, sea 2 of large bodies close together. In sea 4 stars and swimmers with arms live lower
down, and small ones with large cells and much fat float above them. In sea 3 small lumps of gills breed fast, and swimming
never took hold.

To see what is of use, bodies with genes of tick 60,000 were put into a new sea, half of them as they were and half of them
without something, twice for each. How many cells descend from either, 5,000 ticks later:

- **Muscles that never move**, seas 1, 2 and 4: whoever could swim was ahead in all six, by 2 to 75 times.
- **No learning**, the same seas: those that learn were ahead by 28% to 75% in five, and by 1% in the sixth, which says nothing:
  two halves of sea 2 that lacked nothing ended up 8% and 14% apart.
- **Bodies of tick 10,000 against those of tick 60,000**, seas 1 and 2: the later ones were ahead in all four, by 15 to 170 times.

Not everything that is common is of use. A quarter of all cells in sea 2 were shells at tick 60,000, though hardly anybody bites
there. With gills in their place such bodies did about 20 times better, and by tick 100,000 shells were down to 14%. Sea 4 has
many jaws instead, and there gills in their place made no difference (4% and 10% fewer).

Hunters did not come to much in any of the four: about a quarter of the cells are jaws at most, and few of them ever bite.
Eyes all but vanish.

## What is put in, and what is not

Put in: the eight jobs, the way genes are read, so that limbs come in pairs, rings and chains, and the numbers in the rules.
I tried out many until seas came about in which much happens. So this shows what such rules can lead to, not what they must
lead to.

Not put in: which jobs go together, any body, any way to swim, plants, hunters, species, what is fit, or a goal.

## What the tests hold it to

`blood test examples/thalassa/life_tests.blood`. The same sea comes out on one thread and on many, and after a save. Energy
and matter add up. The fast paths agree with slow, obvious ones on random input. A wave along a tail takes a
body far, and a tail of one stiff piece does not. Files that are no sea are refused, whatever is in them.
Sixty-six mistakes were planted in copies, one at a time, and for each of them a test fails.

## Where it comes from

- Bodies as a graph of parts, copied and changed, moved by what water does to them: Karl Sims, *Evolving Virtual Creatures*,
  SIGGRAPH 1994, [10.1145/192161.192167](https://doi.org/10.1145/192161.192167).
- Soft bodies that grow cell by cell and learn to swim by evolution: Joachimczak, Suzuki and Arita, *Fine Grained Artificial
  Development for Body-Controller Coevolution of Soft-Bodied Animats*, 2014.
- Swimming from lengthwise and sideways drag: Gray and Hancock, *The Propulsion of Sea-Urchin Spermatozoa*, 1955.
- A copied gene is free to become something else: Force, Lynch and others, *Preservation of Duplicate Genes by Complementary,
  Degenerative Mutations*, Genetics 151, 1999.
- No goal but to live, with energy that has to be found: Yaeger's Polyworld, [1112.4906](https://arxiv.org/abs/1112.4906) on
  how it goes on, and [ALIEN](https://github.com/chrxh/alien), which does this with particles on a graphics card.
- Wants that change with what comes of them, and the genes for that: Rescorla and Wagner, 1972; Ackley and Littman,
  *Interactions between Learning and Evolution*, 1991.
- A gene that does nothing, to see what chance alone does: Bedau and others, 1998.
- Particles that hold on to each other by type: Ventrella's *Clusters*, and Particle Life. An earlier version of this sea
  worked that way. It made clumps, but no animals.
