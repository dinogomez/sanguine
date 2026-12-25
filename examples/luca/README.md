# Luca

A flat sea that begins with one living cell. Nothing is ever put in after that: every other cell comes of a division. Now and then
a copy goes wrong. The sea sets problems, and each has an answer that costs something. Over time there are hunters, moulds that
live on the dead, suckers that hold on to others and drink, life at vents in the dark, bodies that sleep through the night, and
plants with spikes or shells. The name is that of the last universal common ancestor, which all life on Earth shares.

```bash
blood build --release --lto full examples/luca -o out/luca
out/luca 5 60000 one.sea story.csv    # sea 5: a line every 512 ticks, then two files
out/luca one.sea 1000                 # on from there
out/luca 1 no-night 40000             # a sea without night; no-remains and no-smoke take away other needs
```

A `.sea` file is the whole sea, to the bit, and `examples/luca_window` shows it. The table in the `.csv` says what lived when. The
sea has a surface and a bottom, but no walls: whoever leaves on one side comes in on the other.

## The rules

1. **Leaves** take matter from the water, faster where there is light. There is less light in the deep, and the sun goes round the
   sea, with night behind it. **Plumes** do the same on the smoke of three vents in the floor.
2. **Living costs.** Whoever is awake gives matter back to the water all the time, the more the larger it is, and more for a
   mouth, a sucker, an eye, and a tail that pushes. All matter is in the water, alive or dead, and there is always the same amount
   of it.
3. **Growing.** A cell that is nearly full buds what its genes ask for. Such a bud stays joined by a strut, and grows anew if it
   is lost.
4. **Being born.** A cell that is full and lacks nothing sets a cell free, if its genes let it, and that begins a new life with a
   copy of the genes. In one copy of five there is a mistake, or a few. Every mistake also changes the scent a little.
5. **Mouths** eat what is in front of them: strangers, which is who smells different enough, and whoever died less than 200 ticks
   ago. They eat best what is small beside them: of a whole body six times as heavy as the mouth they get half as much. Nine
   tenths of a bite go to the eater, the rest into the water. Of two mouths that could bite each other only the larger does.
6. **Moulds** eat the dead and nobody else, make four fifths of them their own, and need little to live. What has lain there for
   longer than 200 ticks is food for moulds alone.
7. **Suckers** hold on to a stranger that they touch, however large, and drink from it for as long as both live and the sucker is
   awake.
8. **Defence.** A spike wounds every strange mouth and sucker that comes near, and a mouth that is hurt cannot bite. The more of a
   body is shell, the harder it is to bite, to wound and to drink from.
9. **Moving.** The water turns in slow eddies, and carries everybody along, and what is dissolved in it too. A mouth, a mould or a
   sucker that begins a body creeps, and tails push hard. Such a body turns to where its genes say: to matter, to food, to its
   kin, to whoever could eat it, or away from them, and to the brightness it likes. They say it twice, for when it starves and for
   when it is full. Eyes see farther, where there is light. Who keeps still or sleeps is noticed only from half as far.
10. **Sleep.** A body whose first cell feeds and has lost half of its matter falls asleep, if its genes let it. It lets go of its
    buds and pays a fifth of what the cell has left, and nothing from then on, until there is food again. Mouths never sleep.
11. **Dying.** A cell that has lost two thirds of the most it had since it last budded, slept or woke dies, and one in 4,000 dies
    in each tick just so. The buds of a dead cell are on their own. The dead sink, clump, and dissolve very slowly.

## Needs, and what answers them

The rules say what can be done. Who does it is not given: the first cell is a leaf that does nothing else, and every way of living
below came of mistakes that paid. A need is a problem that the sea sets, and three of them can be taken away. That is the test: an
answer that comes of need has to go away with the need.

| the need | taken away with | what answers it | with the need | without it |
|---|---|---|---|---|
| the dead lie about | `no-remains` | moulds | 20 of 100 bodies | 1.1 |
| night comes round | `no-night` | bodies asleep | 12 | 1.4 |
| vents smoke in the dark | `no-smoke` | plumes | 5.1 | 0.7 |
| others bite and drink | see below | spikes | 28 | 0.5 |

The numbers go by what the genes build, except for sleep. They are means from tick 20,480 to 40,960 of twelve seas each, seeds 1
to 12, and of the first eight for the last row. In every single sea the answer was more common with its need. In the first three
rows the other answers stay, though some become up to two and a half times as common or as rare.

The last need is made by the living themselves. It was taken away in a copy of the code in which mouths and suckers get nothing
from the living. What remains in the last column is about what mistakes keep making by themselves: eyes, which answer nothing
here, are just as rare with all needs. Chains of leaves stay about as common or become more so, whichever of the four is gone, so
what they are good for is not known.

## How it pans out

Twelve seas, seeds 1 to 12, each 61,440 ticks long. This is how many of 100 bodies had what, on average. A body counts for
everything that its genes build when it is grown up. A hunter has a mouth and a tail, and *several leaves* leaves out who also
eats others. *Asleep* is who sleeps at that moment.

| tick | bodies | several leaves | mouth | hunters | mould | sucker | plume | spikes | shell | eye | asleep |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 5,120 | 4,914 | 13 | 36 | 2.3 | 6.3 | 4.0 | 0.9 | 4.9 | 1.8 | 1.1 | 0.9 |
| 10,240 | 5,412 | 17 | 33 | 5.3 | 14 | 6.3 | 3.6 | 14 | 1.5 | 0.7 | 1.5 |
| 20,480 | 6,769 | 21 | 29 | 4.5 | 20 | 8.7 | 3.6 | 18 | 2.0 | 0.9 | 6.2 |
| 40,960 | 9,702 | 26 | 34 | 5.7 | 23 | 11 | 6.6 | 30 | 1.5 | 0.5 | 15 |
| 61,440 | 13,024 | 21 | 36 | 4.5 | 30 | 18 | 5.0 | 43 | 1.5 | 0.5 | 15 |

So mouths that creep come first. Moulds, suckers and spikes catch on within the first few thousand ticks. Hunters need two things
at once, and take from 1,000 to 21,000 ticks, bodies that sleep from 3,000 to 13,000. In all twelve seas hunters were at some time
more than 3 in 100 bodies, and in seven of them more than 10 in 100 for 5,000 ticks. Two of three that die were bitten, stung or
drunk from just before.

Fewer have it on them than in their genes: the young have not grown it yet, whoever slept has let go of it, and a limb that came
loose counts as a body too. What bodies really live on, by the weight of their cells, at tick 40,960 of the first eight seas: 67
in 100 on light, 18 on what they bite, 6.7 on the dead, 4.5 on smoke, and 3.7 on what they drink. Without remains 0.1 live on the
dead, and without smoke 0.3 on smoke.

Moulds clean up: of what fell dead in the old seas in 2,048 more ticks they ate 37 in 100, and mouths 48 while it was fresh. The
rest dissolved.

No two seas are alike. Sea 5, with which the window begins, was picked because hunters stay in it to the end.

A tick takes about 3 ms with 7,000 cells and 8 ms with 19,000 on one core of a small server. In a browser it
takes less than twice as long and gives the same bits.

What did not work is as telling:

- **Eyes** do not pay. They are as rare as mistakes make them, probably because in so full a sea nobody has to look far for food.
- **Plants that swim** are 2 in 100 while there is free water to reach, and gone once the sea is full. **Shells** stay rare beside
  spikes.
- **The dead** nearly cost the sea its hunters. When they lay about for long, a quarter of all matter was in them, less was alive,
  and those who live on others who live on others were the first to go. They came back when the sea was given two thirds more
  matter.
- **An answer outlives its need.** Nearly all in an old sea can sleep, though one in seven does. What costs little and came along
  with a line that does well stays for a long time.

What is given is the rules, the nine jobs that a cell can have (leaf, mouth, tail, spike, shell, eye, mould, sucker, plume), and
how genes describe a body. Two choices help: a mistake that makes a mouth, a mould or a sucker also makes the body want food, and
any other new kind of cell some thing at random, and the numbers were tuned by hand until no way of living ended all others. Who
eats whom, which bodies there are, who hunts, who sleeps, who drinks and who grows spikes is not given.

## Genes

A genome is 111 bytes. It has eight rows, one for each kind of cell, and a body begins with one of the first kind. A row says what
job that kind has, how large it gets, how much it gives to a bud, how long its struts are, whether it can set cells free, and two
sets of buds: how many (one, a mirrored pair, or three to five around), of which kind, and where. Kinds bud only themselves, so
many times in a row, and later ones, so every body is finished some time. The rest say what the body wants when it starves and
when it is full, how hard it swims when it wants nothing, which brightness it likes, how it smells, how strange somebody has to
smell to be food, and whether it sleeps.

A mistake can change a number, turn a cell into something else, take a limb away, or add one: more of the same in a row, a kind
that the body has already, or a copy of a kind that becomes something new.

A branch of the tree begins when a mistake gives a body another way of living: another set of jobs, several leaves in place of
one, or sleep. Branches that never had 12 bodies at a time are forgotten once they are gone, unless one that is remembered came
from them.

## Where the rules come from

- That cells which do not part after dividing are enough to begin with bodies: snowflake yeast, [Ratcliff and others
  2012](https://pmc.ncbi.nlm.nih.gov/articles/PMC3277146/).
- That eaters keep variety, because they thin out whatever is common: Tierra, which also began with one ancestor, [Ray
  1991](https://tomray.me/pubs/alife2/Ray1991AnApproachToTheSynthesisOfLife.pdf).
- That those who live on what others leave can stay beside them for good if good and bad times take turns: [Rocabert and others
  2017](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC5391122/). Here it is day and night.
- That to rest through bad times pays though it costs: microbes that wait as seeds and spores, [Lennon and Jones
  2011](https://doi.org/10.1038/nrmicro2504).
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
