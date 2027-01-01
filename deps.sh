#!/bin/sh
# Fetches what the engine links to, each file checked against a known fingerprint: deps.sh [linux] [windows]. Nothing it fetches is committed.
set -eu
cd "$(dirname "$0")"; here=$PWD; tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
WGPU=https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.0.0
SDL=https://github.com/libsdl-org/SDL/releases/download/release-3.4.8
STB=https://raw.githubusercontent.com/nothings/stb/21866938dc8288aec83f31bb02e655a0d3847cd7
get() { curl -fsSL -o "$tmp/$1" "$2"; echo "$3  $tmp/$1" | sha256sum -c - >/dev/null || { echo "$1 is not the file we expect" >&2; exit 1; }; }
unzip_to() { mkdir -p "$tmp/$2"; if command -v unzip >/dev/null; then unzip -q "$tmp/$1" -d "$tmp/$2"; else python3 -I -m zipfile -e "$tmp/$1" "$tmp/$2"; fi; }
mkdir -p deps/include/SDL3
get stb_truetype.h $STB/stb_truetype.h 428cfe93520f2aed5e413a220b0db5bba5b17e2ebe5a64e4a8efa9eeeb67ec5f
get stb_vorbis.c $STB/stb_vorbis.c 97a8febc738e6a29fafc8d8bc557c7f17ad3db7ba6544485f59395cc6008b764
cp "$tmp/stb_truetype.h" deps/include/; cp "$tmp/stb_vorbis.c" deps/
for os in "${@:-linux}"; do
  mkdir -p "deps/$os"
  case $os in
    linux)
      get w.zip $WGPU/wgpu-linux-x86_64-release.zip cf614af80f23c6364a13f6569e7ae4ca7367ebf6062e3d3d6e80e205264636b4
      get sdl.tgz $SDL/SDL3-3.4.8.tar.gz e9fff7467fb60f037e6708da18b25560649e4c63edc2a69bb871b960d9cbfbba
      unzip_to w.zip w; cp "$tmp/w/lib/libwgpu_native.so" deps/linux/; cp -r "$tmp/w/include/webgpu" deps/include/
      tar -xzf "$tmp/sdl.tgz" -C "$tmp"; cp "$tmp/SDL3-3.4.8/include/SDL3/"*.h deps/include/SDL3/
      cmake -S "$tmp/SDL3-3.4.8" -B "$tmp/build" -DCMAKE_BUILD_TYPE=Release -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF >/dev/null; cmake --build "$tmp/build" -j "$(nproc)" >/dev/null
      cp -L "$tmp/build/libSDL3.so" deps/linux/libSDL3.so; cp deps/linux/libSDL3.so deps/linux/libSDL3.so.0;;
    windows)
      get w.zip $WGPU/wgpu-windows-x86_64-msvc-release.zip 6ec736b6e7c7259ee5d13cdd06eac4407d1f38539b2e555cbe7040e6098f9dd9
      get sdl.zip $SDL/SDL3-devel-3.4.8-VC.zip a91a4f7b64ce29f1c6a4bd5ea648b18380810f7c4ac8a332fc86bd9d3ad17131
      unzip_to w.zip ww; cp "$tmp/ww/lib/wgpu_native.dll" "$tmp/ww/lib/wgpu_native.dll.lib" deps/windows/; cp -r "$tmp/ww/include/webgpu" deps/include/
      unzip_to sdl.zip sw; cp "$tmp/sw/SDL3-3.4.8/lib/x64/SDL3.dll" "$tmp/sw/SDL3-3.4.8/lib/x64/SDL3.lib" deps/windows/; cp "$tmp/sw/SDL3-3.4.8/include/SDL3/"*.h deps/include/SDL3/;;
    *) echo "deps.sh [linux] [windows]" >&2; exit 1;;
  esac
done
echo "deps are in $here/deps"
