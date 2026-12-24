# Thalassa

A sea of 48,000 particles. Many are dust, the others are cells of bodies that grow, swim, hunt, flee, defend themselves,
learn, breed and die. What they look like, which organs they have and how many species there are is nowhere written down.

```bash
blood build --release examples/thalassa -o out/thalassa
out/thalassa 2 30000 one.sea story.csv one.rough    # sea 2, from nothing: a line every 1,000 ticks, then three files
out/thalassa one.sea 1000                           # on from there
```

A `.sea` file is the whole sea, to the bit, and a `.rough` one is for `examples/thalassa_window`, where one can watch it.
`bits=6` after the seed makes a sea half as wide. The sea has a ground and a surface, but no walls: whoever leaves on one
side comes in on the other.

## The rules

1. **Light.** Dust, which is all that is loose and not dead flesh, soaks it up, and so do leaves. The more energy is in a
   grain, the larger it is. All that is above the same patch of ground shares the light there, and there is less in the deep.
2. **Food.** A gill takes hold of dust that touches it. A jaw takes what is dead, and bites cells off strangers, but only
   off bodies smaller than its own. With each cell it also gets up to 30 cells' share of the energy that the other had
   stored. The closer the two are in size, the less of the meal is left after the fight, and nobody bites while it still
   swallows. A shell is hard to bite through, and a hunter that touches a spine loses the cell that did.
3. **Growth.** What a body has caught becomes its next cell, where its genes say. It starts as a small copy of itself.
4. **Birth.** A body that is grown up and has as much energy as its genes ask for splits off a small one with a copy of
   them, often with mistakes.
5. **Kin.** Every mistake also changes the scent a little, up or down. Bodies that smell about the same do not bite each other. So
   the descendants of one body become strangers to each other in time.
6. **Death.** Every cell costs energy, and so does work. Without energy a body lives on its own flesh, from the outside in.
   One cell in 8,000 is lost in each tick just so, and what does not hold on to the trunk any more falls off. A body that
   has less than a quarter of its cells falls apart. What is dead sinks and rots, and is dust again. No particle is ever
   made or lost.
7. **Movement.** Muscles only bend joints and turn the body. The water resists what is moved sideways more than what is moved
   lengthwise, and all swimming is what comes of that. Nothing pushes a body to where it wants to go, but a jaw that has
   bitten pulls the two together until it has swallowed.
8. **Wants.** A body notices food, light, its own kind and where they go, the best one it could bite, near and small, and the
   worst that could bite it, near and full of jaws. Eighteen genes say how much it goes for each of these six, or away from
   it: when it is calm, how much more or less when it is hungry, and when it is alarmed. In the first bodies they all say: not
   at all. Meals, wounds and how much light it gets change the wants in a lifetime. A child inherits what its parent was born
   with, not what it learnt.
9. **Alarm.** A wound alarms a body, and so does whoever could bite it, the more the closer and the fuller of jaws. It can take alarm from its own kind
   too, if its genes say so.

Pools of light wander, come and go, so there is no place where one can stay for good.

## Genes

A genome is 230 bytes: up to eight parts, and a few things about the whole: how large it gets, how fast it beats, what it wants, how
fast it learns, how often copying goes wrong. Each part says on which other part it grows and
where, how long, wide and thick it is, how many there are around it (one, a mirrored pair, a ring) and in a row, how large
its cells are, which of eight jobs they do inside and at the skin, and how it swings. The jobs are leaf, gill, jaw, muscle,
shell, spine, eye and fat.

Copying goes wrong in four ways: a gene changes a little, or altogether; a part is copied and is then free to become
something else; one is lost; or a new one is thrown together. The first bodies are thrown together by chance, and
now and again a new one is.

A species is a branch of the tree: everybody whose genes are close to those of its first. No rule reads it.

## How it pans out

Four seas from nothing, 100,000 ticks each. `2 100000` makes the second one again, to the bit.

| at tick 10,000 and at tick 100,000 | sea 1 | sea 2 | sea 3 | sea 4 |
|---|---|---|---|---|
| living cells | 24,058 and 30,756 | 24,672 and 32,563 | 30,049 and 35,570 | 26,357 and 37,974 |
| bodies | 603 and 186 | 1,004 and 834 | 499 and 265 | 533 and 710 |
| cells of a grown body: one in ten has fewer, the typical one, one in ten has more | 21, 39, 55 and 68, 169, 336 | 13, 25, 43 and 17, 30, 38 | 41, 68, 92 and 113, 168, 205 | 32, 52, 78 and 36, 53, 79 |
| cells of the largest body there is | 164 and 400 | 217 and 400 | 398 and 232 | 121 and 362 |
| cells that are leaves | 10% and 42% | 12% and 24% | 2% and 68% | 12% and 24% |
| cells that are jaws | 2% and 10% | 18% and 17% | 11% and 4% | 7% and 15% |
| cells that are spines or shells | 17% and 27% | 9% and 6% | 0% and 0% | 13% and 9% |
| flesh, alive or dead, in what they eat | 0% and 50% | 16% and 55% | 5% and 34% | 5% and 50% |
| species of 50 cells or more | 33 and 25 | 54 and 20 | 19 and 31 | 36 and 39 |

At first small bodies live on dust. Then some grow leaves and some grow jaws, and from there on every sea goes its own way:

- **Sea 2 has hunters and prey.** At the end 63 hunters, two fifths of them jaws and hardly any leaves, live on hundreds of
  grazers. A grown hunter has about 240 cells and a grazer 30 smaller ones, so that it weighs a tenth as much. Most grazers
  are of two kinds: 336 with spines, and 290 without.
- **Sea 1 has armour.** Its largest are omnivores of about 320 cells, a fifth of them shells, with spines and eyes. They hunt
  leafy rowers half their size, which are one fifth spines.
- **Sea 3 has giants that are seldom bitten.** 201 of its 265 bodies are of one species, about 170 cells large and mostly leaves.
- **Sea 4 has much of everything in one body**: leaves, gills, jaws, spines and fat in bodies of about 55 cells that bite each
  other, and next to them others without jaws.

What they do was measured over the next 1,000 ticks, for all that are at least two of five steps grown up. Straight at something
counts 100%, any way at all 0%, and straight away from it −100%.

| | sea 1 | sea 2 | sea 3 | sea 4 |
|---|---|---|---|---|
| hunters swim towards the nearest they could bite | 36% | 24% | 22% | 0% |
| whoever is alarmed swims away from the nearest that could bite it | 15% | 19% | 18% | 16% |
| goes the way its nearest kin goes, and the way anybody goes | 24% and 6% | 19% and 2% | 17% and 5% | 32% and 10% |
| cell widths to the nearest kin, and to it if all were placed by chance | 17 and 22 | 13 and 17 | 12 and 14 | 9 and 13 |
| cells bitten off | 5,676 | 11,964 | 586 | 3,193 |
| cells that hunters lose to spines | 87 | 1,437 | 114 | 1,991 |

Nobody told them to. To see what is of use, half of the bodies in question, by lot, got something that the other half did not
get, in the seas of tick 50,000. This is how many cells there were for each cell of the other half after 1,000 ticks, give or
take the error of the mean of five or six tries. Hunters are those with a tenth of their flesh or more in jaws, and grazers all
others.

| | sea 1 | sea 2 | sea 3 | sea 4 |
|---|---|---|---|---|
| hunters that go for prey, against such that do not | 2.8 ± 3% | 4.0 ± 13% | 1.4 ± 9% | 1.4 ± 6% |
| grazers that turn away from hunters, against such that do not | 2.2 ± 11% | 2.6 ± 15% | | 1.1 ± 6% |
| grazers that stay with their kin and go along, against such that do not | 1.1 ± 13% | 0.7 ± 13% | | 1.1 ± 4% |
| grazers, with both halves alike | 1.3 ± 21% | 1.1 ± 7% | | 1.0 ± 4% |
| those that learn, against such that do not | 2.3 ± 8% | 2.7 ± 3% | 2.2 ± 6% | 1.5 ± 3% |
| those with jaws, against the same with gills instead | 1.3 ± 6% | 5.8 ± 12% | 1.0 ± 8% | 1.3 ± 4% |

In the first four rows nobody in question could learn, or was born with any want but for food and light, so that only the one
thing was tested, at its strongest. In sea 3 there were too few grazers. So hunting and learning pay in all four seas.
Fleeing pays by a lot in seas 1 and 2, and makes no clear difference in sea 4. Three things are less than they seem:

- **Herds.** That kin are together and go the same way is a fact, but no sea showed that it is of use. Where those genes were
  taken away nothing came of it, and in sea 2 a strong pull towards kin did harm. Some of it may just be that children start
  next to their parents and want the same.
- **Spines** are about worth what they cost. With gills in their place, spiny bodies did neither better nor worse, within 3% to
  9%, at tick 100,000 in seas 1, 2 and 4.
- **What they are born to want** made little difference while they could learn: with all of it taken away they did up to 9%
  worse or 6% better. A few meals, and they like to hunt.

## What is put in, and what is not

Put in: the eight jobs, the way genes are read, so that limbs come in pairs, rings and chains, that a meal feels good and a wound
bad, that the larger one bites the smaller one, that muscles row towards what a body wants, and the numbers in the rules.
I tried out many until seas came about in which much happens. So this shows what such rules can lead to, not what they must
lead to.

Not put in: which jobs go together, any body, any way to swim, who hunts, who flees, who stays with whom, species, what is fit,
or a goal.

## What the tests hold it to

`blood test examples/thalassa/life_tests.blood`. The same sea comes out on one thread and on many, and after a save. Energy
and matter add up. The fast paths agree with slow, obvious ones on random input. A wave along a tail takes a
body far, and a tail of one stiff piece does not. Files that are no sea are refused, whatever is in them,
and so are those that would take far longer to open than their size lets one expect.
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
- Whoever is larger eats whoever is smaller, and food chains come of it: Loeuille and Loreau, *Evolutionary Emergence of
  Size-Structured Food Webs*, PNAS 102, 2005.
- That hunters lose sight of one among many is enough for herds to evolve: Olson, Hintze, Dyer, Knoester and Adami, J. R. Soc.
  Interface 10, 2013. I tried that here too. It changed nothing, so it is not in.
- A gene that does nothing, to see what chance alone does: Bedau and others, 1998.
- Particles that hold on to each other by type: Ventrella's *Clusters*, and Particle Life. An earlier version of this sea
  worked that way. It made clumps, but no animals.
