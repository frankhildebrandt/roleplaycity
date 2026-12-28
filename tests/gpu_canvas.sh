#!/bin/sh
# Standalone GPU test using local shader tools and raymath headers. Pass vulkan to test MoltenVK on macOS.
set -eu
cd "$(dirname "$0")/.."
deps="${RPC_BUILD_DIR:-build-public}/_deps"
out=build-next-canvas
mkdir -p "$out/source"
cp shaders/ink.vs shaders/ink.fs shaders/tone.glsl "$out/source/"
python3 -B scripts/shaders/compile.py --source "$out/source" --output "$out/shaders/gpu"
"${CXX:-c++}" -std=c++20 -O2 -Wall -Wextra -Wpedantic -Werror \
    -Inative -isystem "$deps/raylib-src/src" native/gpu/canvas.cpp native/gpu/paint.cpp \
    native/gpu/shader.cpp tests/gpu_canvas.cpp $(pkg-config --cflags --libs sdl3) -o "$out/gpu_canvas"
cd "$out"
if [ "$#" -eq 0 ]; then
    case "$(uname -s)" in
        Darwin) set -- metal ;;
        *) set -- vulkan ;;
    esac
fi
for driver do ./gpu_canvas "$driver"; done
