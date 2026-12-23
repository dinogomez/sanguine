---
name: sanguine
description: Write, play, test and debug games with the Sanguine engine in Blood. Use when a task touches a Sanguine game or a program that speaks its JSON-lines protocol.
---

# Sanguine

Two whole games to copy from: `examples/hello/hello.blood` (75 lines) and
`examples/breakout/breakout.blood` (physics, contacts, commands, particles, a test with a bot).
`blood map --sig --kind fn 'sanguine.Scene.*'` lists the functions of a type, and `blood show --docs
sanguine.Scene.mesh` tells about one wherever its name does not say it all.

## Start one

In this repository, a new folder under `examples/` with a `package.blood` and a `.blood` file like
those of `hello` is a game. A game of your own is a workspace that holds the engine as well:

```bash
mkdir -p mygame/game && cd mygame
git clone https://github.com/dinogomez/sanguine engine          # or: git submodule add
cp engine/package.lock .
cp engine/examples/hello/package.blood engine/examples/hello/hello.blood game/
echo 'Workspace { members: ["game", "engine/sanguine", "engine/serve"] }' > workspace.blood
blood build hello.main -o out/hello
```

Then call it something else than `hello`, in both files. Blood takes no workspace member from outside
the folder, and `blood pkg add` is no way around it: to a package from elsewhere the pool of threads
is a capability, and the engine asks for none.

## Shape of a game

- **Components** are small structs, `@derive(Copy, sanguine.Component)`. Each field needs a default if
  an agent is to leave it out.
- **The table** lists them, one `Vec` each: `@derive(sanguine.Table, sanguine.Component) pub struct Parts
  { pub pos: Vec<Pos> = [], .. }`. `Parts.bits()` gives one bit per column. At most 64 columns.
- **Resources** are all other state, one struct. **Input** is what the player does, another.
- `setup` makes tick 0, `tick` is the rules, `view` fills a `Scene`. `serve.run` does the rest.

Everything a tick depends on must be in the world, the resources or the input. Then saves, hashes,
replays and `diff` just work. State kept anywhere else breaks all four.

## Rules in a tick

```
let (c, dt) = (Parts.bits(), s.dt)
s.world.each(c.pos | c.vel) { mut t, ids =>          // chunks of entities that have both
    for i in 0..ids.len() { t.pos[i].at = t.pos[i].at.add_scaled(t.vel[i].by, dt) }
}
```

- Copy what you need of `s` into locals before `each`: inside it, the world is lent out.
- `scan` reads, `each` writes, `each_without` skips some, `par_each` uses the pool for big worlds.
  Never add or remove rows inside them: note it in a `sanguine.Commands` and `s.world.apply(mut cmds)`
  after.
- One entity: `get(e, want) { t, i => .. }` gives an `Option`, `edit` changes it, `insert` and `remove`
  change which components it has. An id of a dead entity is refused, never someone else's.
- Randomness: `let r = s.random(3)`, with its own number for each use in a tick, then `r.below(6)` or
  `r.range_f32(-1.0, 1.0)`. Nothing else.
- Counters that agents can reach: `wrapping_add`. A trap ends the program.
- `s.note("bounce", e, speed)` tells whoever watches. Notes are not state.
- Look things up in a `Map`, but never loop over one: a save sorts its keys, so a loaded game would go
  another way. Loop over `let names = m.keys(); names.sort()`.
- `Events<T>` in the resources carry messages between systems, `Tree` and `Parent` hang entities from
  others, `Physics` moves bodies, `Particles` make sparks. The few lines to paste are in the doc
  comments of `Events`, `Tree.update` and `Particles`, and at the top of `sanguine/physics.blood`.

## Play it

One JSON request per line in, one reply per line out, in order. Start with `{"id":1,"method":"hello"}`
and `{"id":2,"method":"schema"}`: together they list all methods and types with working examples.

```bash
blood build breakout.main -o out/breakout
out/breakout --out out --strict < session.jsonl > replies.jsonl
```

- `step` takes `until`: run to the tick where something happens instead of polling.
- `snapshot`, then try something, then `diff`, then `restore`: ask "what does this change?" directly.
- `check` with `--strict` makes a session a test: the exit status is 3 if any check failed.
- `render` with `pick` says which entity is at a pixel. Look at a picture before you trust a scene.
- A refusal names the method and an example of what would work. Nothing refused has changed anything.
- `reset` with `{"seed":7}` starts another game. Same lines, same bytes out: a bug report is a file of
  requests.

## Test it

```
provide { std.tasks.PoolTasks } {
    let s = sanguine.Sim.new<Parts, Court, Input>(4)
    setup(mut s)
    for _ in 0..600 { s.input.push = aim(s); s.step { mut s => tick(mut s) } }
    assert sanguine.fingerprint(s) == sanguine.fingerprint(replayed)
}
```

`sanguine.save(1, s)` gives bytes, `sanguine.load(1, bytes)` the game back; 1 is your version. A good
test saves half way, plays both on and compares fingerprints. Also run with `BLOOD_THREADS=1` and `4`.

## When something is off

- **The ball stops bouncing, a stack sinks, a body is ignored**: `Body` and `Physics` say what the limits
  are, and `bodies.refused()` names bodies left out for a NaN or an impossible size.
- **A load is refused**: a type changed since the save. Saves do not migrate.
- **Different hashes on two runs**: state outside the `Sim`, or a clock: the compiler lets
  `std.perf.now_ns` pass.
- **Different hashes some time after a load**: a rule loops over a `Map`.
- **Slow**: `blood build` already optimizes. `AGENTS.md` says what costs time in a hot loop.
