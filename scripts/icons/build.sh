#!/bin/sh
set -eu

cd "$(dirname "$0")/../.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

icons="$work/RoleplayCity.iconset"
mkdir "$icons"
for size in 16 32 128 256 512; do
    for scale in 1 2; do
        pixels=$((size * scale))
        name="icon_${size}x$size"
        if [ "$scale" = 2 ]; then name="$name@2x"; fi
        sips -z "$pixels" "$pixels" assets/roleplaycity.png --out "$icons/$name.png" >/dev/null
    done
done
iconutil -c icns "$icons" -o native/app-icons/RoleplayCity.icns

for size in 16 24 32 48 64 128 256; do
    sips -z "$size" "$size" assets/roleplaycity.png --out "$work/$size.png" >/dev/null
done
python3 scripts/icons/pack.py "$work" native/app-icons/RoleplayCity.ico
