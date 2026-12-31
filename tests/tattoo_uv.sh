#!/bin/sh
# Standalone CPU checks. Use the same raylib image loader as the client.
set -eu
cd "$(dirname "$0")/.."
deps="${RPC_BUILD_DIR:-build}/_deps"
out=build-next-tattoo-uv
mkdir -p "$out/fixture/assets/characters/ink"
cp assets/characters/ink/regions.bin "$out/fixture/assets/characters/ink/"
case "$(uname -s)" in
    Darwin) set -- -Wl,-dead_strip -framework Cocoa -framework IOKit ;;
    *) set -- -lGL -lm -lpthread -ldl -lrt -lX11 ;;
esac
"${CXX:-c++}" -std=c++20 -O3 -Wall -Wextra -Wpedantic -Werror -Inative -isystem "$deps/raylib-src/src" \
    native/graphics/tattoos.cpp tests/tattoo_uv.cpp "$deps/raylib-build/raylib/libraylib.a" "$@" -o "$out/tattoo_uv"
"$out/tattoo_uv" --fixture
"$out/tattoo_uv"
"${CXX:-c++}" -std=c++20 -O3 -Wall -Wextra -Wpedantic -Werror -Inative -isystem "$deps/raylib-src/src" \
    native/graphics/ink_canvas.cpp native/graphics/ink_loader.cpp native/graphics/ink_mesh.cpp \
    native/graphics/rig_file.cpp -pthread tests/ink_canvas.cpp \
    "$deps/raylib-build/raylib/libraylib.a" "$@" -o "$out/ink_canvas"
"$out/ink_canvas"
