# Working on Sanguine

- `export PATH=$HOME/.blood/bin:$PATH`. Then `blood check`, `blood lint`, `blood test [FILE or 'full test name']`.
  Do not run `check` or `lint` while `test` runs: it reports a false refusal.
- Learn Blood from `blood guide`, not from memory. It is young and changes.
- To write a game, read `skills/sanguine/SKILL.md`. To change the engine, read the module's doc comments.

## Rules

- `sanguine` keeps `caps: []`. Input and output live in `serve` and in games.
- Same seed and inputs, same bits: no clock, no entropy, no order that depends on threads. Split work
  into pieces of a fixed size, never by the number of threads.
- Whatever reads bytes or JSON refuses bad input with an error. It never traps, and it never takes time
  or memory out of proportion to the input.
- A new fast path comes with a test against a slow, obvious version, on random input.
- After writing a test, plant the bug it is for in a copy, and see it fail.
- Fewer lines are better. No code for needs nobody has. Comments say why, for someone new.
- Measure before and after: `blood bench`, or `blood run --release bench.main -- pictures`.

## What costs time

- Hot loops are `@inline(never)` functions over slices that `requires` equal lengths. Inlined into a
  caller that reaches a column through a `Vec`, the compiler checks each column against itself for
  overlap and gives up on SIMD.
- Handing work to the pool costs about 15 us. Below that, stay on one thread.
- Arithmetic is checked in release too, SIMD included: `wrapping_add` where wrapping is meant.

## Recorded files

`examples/hello/session.expected.jsonl` changes with any change to replies, saves or the hello game.
Record it again as `hello_tests.blood` says, and read the difference before you commit it.
