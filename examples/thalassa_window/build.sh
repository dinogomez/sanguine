#!/bin/sh
# Builds the page out/thalassa.html around a sea, and more of them to go to, from the root of the repository:
#     examples/thalassa_window/build.sh FILE.rough...
# WebAssembly needs a clang as new as Blood's own; BLOOD_CC says where it is, if the system's is older.
set -e
for file in "${@:-}"; do [ -r "$file" ] || { echo "use: $0 FILE.rough... ($file cannot be read)" >&2; exit 1; }; done
mkdir -p out
blood build --release examples/thalassa_window --target wasm32-unknown-unknown --emit cdylib -o out/sea.wasm
page=examples/thalassa_window/page.html
ark() { printf '<script class="ark" type="text/plain" title="%s">\n' "$(basename "$1" .rough)"; gzip -9nc "$1" | base64 -w 0; printf '\n</script>\n'; }
{
  sed '/^@WASM@$/,$d' $page
  gzip -9nc out/sea.wasm | base64 -w 0; echo
  sed '1,/^@WASM@$/d;/^@ARK@$/,$d' $page
  ark "$1"; shift
  sed '1,/^@ARK@$/d;/^@MORE@$/,$d' $page
  for more; do ark "$more"; done
  sed '1,/^@MORE@$/d' $page
} > out/thalassa.html
