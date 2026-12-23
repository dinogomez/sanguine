# Window

Primordia in a browser: the same world as `examples/primordia`, bit for bit, compiled to WebAssembly and drawn
with WebGL. One file, no server, nothing loaded from anywhere.

```bash
blood build --release examples/primordia -o out/primordia
out/primordia 1 20000 now.ark                 # a world to begin with
examples/window/build.sh now.ark              # makes out/window.html
```

WebAssembly needs a clang as new as Blood's own; `BLOOD_CC` says where one is, if the system's is older.

`window.blood` hands the page plain numbers: `look` for who is where, with what pieces, and where they were a
tick ago; `count` for the curves; `one` for a single creature. The page runs the world in a worker, so that it
stays smooth however long a tick takes, and bends the bodies in the vertex shader between ticks.
