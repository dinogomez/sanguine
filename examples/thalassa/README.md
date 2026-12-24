# Thalassa

A sea of 96,000 particles, no two of the same size. Most are dust. Some are cells of bodies that grow, swim, feed, bite,
learn, breed and die. What they look like, which organs they have and how many species there are is nowhere written down.

```bash
blood build --release examples/thalassa -o out/thalassa
out/thalassa 1 30000 one.sea story.csv one.rough    # sea 1, from nothing: a line every 1,000 ticks, then three files
out/thalassa one.sea 1000                           # on from there
```

A `.sea` file is the whole sea, to the bit, and a `.rough` one is for `examples/thalassa_window`, where one can watch it.
`bits=6` after the seed makes a sea half as wide. The sea has a ground and a surface, but no walls: whoever leaves on one
side comes in on the other.

## The rules

1. **Light.** Loose particles soak it up, and so do leaves. The more energy is in a particle, the larger it is.
2. **Food.** A gill takes hold of loose particles that touch it. A jaw takes hold of cells of other bodies, if they have
   the one colour that fits it. Neither can take hold of anything larger than itself.
3. **Growth.** What a body has caught becomes its next cell, where its genes say. It starts as a small copy of itself.
4. **Birth.** A body that is grown up and full of energy splits off a small one with a copy of its genes, often with
   mistakes.
5. **Death.** Every cell costs energy, and so does work. Without energy a body falls apart, and is dust again. No particle
   is ever made or lost.
6. **Movement.** Muscles only bend joints. The water resists what is moved sideways more than what is moved lengthwise,
   and all swimming is what comes of that. Nothing pushes a body to where it wants to go.
7. **Learning.** A body turns to what it wants: food, its own kind, smaller or larger strangers, light. Meals make it want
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

A kind is a branch of the tree: everybody whose genes are close to those of its first. No rule reads it.


## What is put in, and what is not

Put in: the eight jobs, the way genes are read, so that limbs come in pairs, rings and chains, and the numbers in the rules.
I tried out many until seas came about in which much happens. So this shows what such rules can lead to, not what they must
lead to.

Not put in: which jobs go together, any body, any way to swim, plants, hunters, species, what is fit, or a goal.

## What the tests hold it to

`blood test examples/thalassa/life_tests.blood`. The same sea comes out on one thread and on four, and after a save. Energy
and matter add up at every tick. The fast paths agree with slow, obvious ones on random input. A wave along a tail takes a
body forward, and one that swings as one piece goes nowhere. Files that are no sea are refused, whatever is in them.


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
