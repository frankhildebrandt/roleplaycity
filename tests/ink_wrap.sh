#!/bin/sh
# The default checks are headless. Pass --views for additional raylib GPU renders.
set -eu
cd "$(dirname "$0")/.."
deps="${RPC_BUILD_DIR:-build}/_deps"
out=build-next-ink-wrap
program=ink_wrap
if [ "${1:-}" = --views ]; then program=ink_wrap_views; fi
mkdir -p "$out"
case "$(uname -s)" in
    Darwin) set -- -Wl,-dead_strip -framework Cocoa -framework IOKit ;;
    *) set -- -lGL -lm -lpthread -ldl -lrt -lX11 ;;
esac
"${CXX:-c++}" -std=c++20 -O3 -Wall -Wextra -Wpedantic -Werror -Inative -isystem "$deps/raylib-src/src" \
    native/graphics/ink_canvas.cpp native/graphics/ink_loader.cpp native/graphics/ink_mesh.cpp \
    native/graphics/rig_file.cpp -pthread "tests/$program.cpp" "$deps/raylib-build/raylib/libraylib.a" "$@" -o "$out/$program"
"$out/$program"
