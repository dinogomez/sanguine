#!/bin/sh
# Builds the page out/luca.html, with later ages to go to, from the root of the repository:
#     examples/luca_window/build.sh FILE.sea...
# WebAssembly needs a clang as new as Blood's own; BLOOD_CC says where it is, if the system's is older.
set -e
for file; do [ -r "$file" ] || { echo "use: $0 [FILE.sea...] ($file cannot be read)" >&2; exit 1; }; done
mkdir -p out
blood build --release examples/luca_window --target wasm32-unknown-unknown --emit cdylib -o out/luca.wasm
page=examples/luca_window/page.html
{
  sed '/^@WASM@$/,$d' $page
  gzip -9nc out/luca.wasm | base64 -w 0; echo
  sed '1,/^@WASM@$/d;/^@MORE@$/,$d' $page
  for file; do printf '<script class="ark" type="text/plain" title="%s">\n' "$(basename "$file" .sea)"; gzip -9nc "$file" | base64 -w 0; printf '\n</script>\n'; done
  sed '1,/^@MORE@$/d' $page
} > out/luca.html
