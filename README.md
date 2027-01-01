# Sanguine

The engine of Lazarus Abyss, in [Blood](https://github.com/anomalyco/blood) 0.0.29. It draws, moves bodies, plays sound and reads keys. It knows nothing about the game, never depends on it, and only gets what Lazarus Abyss needs.

The game pins one commit of this repository as a git submodule.

A thin layer of C (`native/`) passes the engine's calls on to wgpu-native (Vulkan, or Direct3D 12) and SDL3 (window, keys, gamepad, sound). It decides nothing itself.

## See it run

```
./deps.sh linux     # or: ./deps.sh windows. Fetches wgpu-native, SDL3 and stb, checks their fingerprints
blood build demo.main -o out/demo
LD_LIBRARY_PATH=deps/linux out/demo                      # a window. Esc quits
LD_LIBRARY_PATH=deps/linux out/demo --shot out/demo.png  # or one picture, always the same
```

`demo/` is a small room made in code, with a turning box, two lamps and a moon. It needs no game files.

For Windows, built from Linux: `BLOOD_CC=<a clang that knows the Windows SDK> blood build demo.main --target windows-x64 -o out/demo.exe`, with the two DLLs from `deps/windows` beside it. Building on Windows itself has not been tried.

`blood check` checks everything, `blood test` runs the tests. `blood test` needs the two libraries where the system looks for them (`/usr/local/lib` and `ldconfig`), because it does not pass `LD_LIBRARY_PATH` on.

## How a frame is made

1. Every body is bent once, by the graphics card, into one shared buffer. All the later steps read it.
2. Shadows. The room's shadow under a light that stands still is drawn once and kept. Only moving bodies and flickering lights are drawn again. Shadows are sharp where a thing touches the floor and soft further away.
3. Depth, then corner darkening and the dust in the air, which every light and its shadow reach into.
4. Where there is water: the room seen from under it, for the mirror.
5. Colour, 4 samples a pixel. Up to 128 lights, sorted into blocks of the view so a pixel only asks the ones near it.
6. Glow, film curve, the grade of the place, and the words on top.

| File | What it holds |
|---|---|
| `render.blood`, `shaders/` | the steps above |
| `gpu.blood`, `platform.blood`, `native/` | the graphics card; window, keys and sound device |
| `world.blood`, `glb.blood` | bodies, clothes, moves and blending; the glTF reader |
| `lights.blood` | lights and their shadow maps |
| `screen.blood`, `sound.blood` | words, shapes, pictures and light over the room, or a whole page without it (`draw_screen`); sound effects and music |

A running game must be able to find `shaders/` and `assets/`: their folder is the first thing `Renderer.new` is given.

## Speed

Measured in the game's two rooms with its test fight running. RTX 4060, i5-12400, Windows 11, other programs open, 2027-01-01:

| | Direct3D 12 | Vulkan |
|---|---|---|
| Landing, 1920x1080 | 3.0 ms (about 330 a second, 2 runs) | 3.5 to 3.9 ms (255 to 286 a second, 3 runs) |
| Flooded room, 1920x1080 | 4.2 to 4.4 ms (228 to 238 a second, 2 runs) | 4.7 to 5.0 ms (201 to 211 a second, 2 runs) |
| Flooded room, 2560x1440 | 6.5 ms (153 a second, 1 run) | 7.7 ms (131 a second, 1 run) |

These are the middle frames. The slowest 1% moved between 4 and 17 ms from run to run with what else the PC was doing, so it says little yet. One Direct3D 12 run is left out: another program had filled the card, and the repeat was normal. Direct3D 12 is the default on Windows for this. It starts slower: about 2.3 seconds against 0.9 for the flooded room, with the shaders already seen once.

## Borrowed

The film curve picture `assets/tonemap.rgb9e5` is Tony McMapface by Tomasz Stachowiak (MIT or Apache 2.0), as shipped with Bevy. wgpu-native (MIT or Apache 2.0), SDL3 (zlib) and stb (public domain or MIT) are fetched, not stored here.

An older, headless engine of the same name was here before. It is in the history, up to commit `8358e9b`.
