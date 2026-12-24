#!/bin/sh
# Builds the page out/thalassa.html around a sea, from the root of the repository:
#     examples/thalassa_window/build.sh FILE.rough
# WebAssembly needs a clang as new as Blood's own; BLOOD_CC says where it is, if the system's is older.
set -e
[ -r "$1" ] || { echo "use: $0 FILE.rough" >&2; exit 1; }
mkdir -p out
blood build --release examples/thalassa_window --target wasm32-unknown-unknown --emit cdylib -o out/sea.wasm
page=examples/thalassa_window/page.html
{
  sed '/^@WASM@$/,$d' $page
  gzip -9nc out/sea.wasm | base64 -w 0; echo
  sed '1,/^@WASM@$/d;/^@ARK@$/,$d' $page
  gzip -9nc "$1" | base64 -w 0; echo
  sed '1,/^@ARK@$/d' $page
} > out/thalassa.html
