#!/bin/sh
# Stage a private check3d entry point. The game, voice chat and networking stay unloaded.
set -eu
mkdir -p build-next-inselgut
studio=$(mktemp -d build-next-inselgut/render.XXXXXXXX)
mkdir -p "$studio/assets/objects" "$studio/games/linden" "$studio/tests" "$studio/views"
cp -R engine shaders "$studio/"
cp -R assets/objects/inselgut_* "$studio/assets/objects/"
cp build-public/roleplaycity "$studio/"
cp games/linden/seats.lua "$studio/games/linden/"
cp tests/inselgut.lua tests/bench_objects.lua "$studio/tests/"
cp examples/inselleben/render.lua "$studio/tests/graphics.lua"
echo "Preview directory $studio/views"
cd "$studio"
exec ./roleplaycity check3d "$@"
