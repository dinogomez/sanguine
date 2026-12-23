#!/bin/sh
# Builds the page out/window.html around a world, from the root of the repository:
#     examples/window/build.sh FILE.ark
# WebAssembly needs a clang as new as Blood's own; BLOOD_CC says where it is, if the system's is older.
set -e
mkdir -p out
blood build examples/window --target wasm32-unknown-unknown --emit cdylib -o out/world.wasm
page=examples/window/page.html
{
  sed '/^@WASM@$/,$d' $page
  gzip -9nc out/world.wasm | base64 -w 0; echo
  sed '1,/^@WASM@$/d;/^@ARK@$/,$d' $page
  gzip -9nc "$1" | base64 -w 0; echo
  sed '1,/^@ARK@$/d' $page
} > out/window.html
