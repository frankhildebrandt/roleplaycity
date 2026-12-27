#!/bin/sh
# Standalone macOS harness using the dependencies already built for the game.
set -eu
cd "$(dirname "$0")/.."
deps="${RPC_BUILD_DIR:-build-public}/_deps"
out=build-next-hud
mkdir -p "$out"

"${CXX:-c++}" -std=c++20 -O3 -DNDEBUG -Wall -Wextra -Wpedantic -Werror \
    -DSOL_ALL_SAFETIES_ON=1 -DSOL_EXCEPTIONS_SAFE_PROPAGATION=0 -DSOL_LUAJIT=1 \
    -Inative $(pkg-config --cflags sdl3) -isystem "$deps/sol2-src/include" -isystem "$deps/raylib-src/src" \
    native/gpu/overlay.cpp native/gpu/paint.cpp native/gpu/typeface.cpp tests/gpu_overlay.cpp \
    "$deps/raylib-build/raylib/libraylib.a" $(pkg-config --cflags --libs luajit) \
    -Wl,-dead_strip -framework Cocoa -framework IOKit -o "$out/gpu_overlay"

if [ "$#" -eq 0 ]; then
    for name in Arial "Arial Bold" "Georgia Bold"; do
        path="/System/Library/Fonts/Supplemental/$name.ttf"
        if [ -f "$path" ]; then set -- "$@" "$path"; fi
    done
fi
"$out/gpu_overlay" "$@"
