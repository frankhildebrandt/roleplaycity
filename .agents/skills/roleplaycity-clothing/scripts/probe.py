"""Find shipped garment meshes and their motion channels without loading the game or the CC0 sources."""

import argparse
import json
import math
from pathlib import Path
import struct
import sys


def describe(stream, doc, start, attrs):
    """Read only the UV pivots and sparse movement values used by the local wardrobe exporter."""
    def block(ref):
        view = doc["bufferViews"][ref["bufferView"]]
        stream.seek(start + view.get("byteOffset", 0) + ref.get("byteOffset", 0))
        return stream.read(view["byteLength"])

    total = doc["accessors"][attrs["POSITION"]]["count"]
    modes = []
    if "_DRAPE" in attrs:
        data = doc["accessors"][attrs["_DRAPE"]]
        sparse = data["sparse"]
        vectors = struct.iter_unpack("BBB", block(sparse["values"]))
        reach = max(math.hypot(r - 128, g, b - 128) for r, g, b in vectors) / 4
        modes.append(f'_DRAPE {sparse["count"]}/{total}, maximal {reach:.1f} mm')
    uv = doc["accessors"][attrs["TEXCOORD_0"]]
    if uv["componentType"] == 5126 and "bufferView" in uv:
        pivots = sum(u < -0.75 for u, v in struct.iter_unpack("<ff", block(uv)))
        if pivots:
            modes.append(f"UV0-Rockmarker {pivots}/{total}")
    return " · ".join(modes) or "nur Skelett und Passform"


def probe(path, wanted):
    """Skip the binary chunk entirely for packs that do not contain a requested mesh."""
    with path.open("rb") as stream:
        magic, version, _, size, tag = struct.unpack("<4sIII4s", stream.read(20))
        if (magic, version, tag) != (b"glTF", 2, b"JSON"):
            raise ValueError(f"Unbekanntes GLB-Format in {path}")
        header = stream.read(size)
        if not any(key.encode() in header for key in wanted):
            return
        doc = json.loads(header)
        for mesh in doc["meshes"]:
            name = mesh.get("name")
            if name in wanted:
                primitive, = mesh["primitives"]
                yield name, describe(stream, doc, 28 + size, primitive["attributes"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("meshes", nargs="+", help="top16 bottom60 openCoat31 dress25 costume11 upper4 dressMandarin")
    parser.add_argument("--assets", type=Path, default=Path("assets/characters"))
    args = parser.parse_args()
    if not args.assets.is_dir():
        parser.error(f"{args.assets} fehlt. Aus dem Projektstamm starten oder --assets angeben.")
    missing = False
    for body in ("male", "female"):
        wanted = set(args.meshes)
        for path in [args.assets / f"{body}.glb", *sorted(args.assets.glob(f"*-{body}.glb"))]:
            for name, info in probe(path, wanted):
                print(f"{path.name} · {name} · {info}")
                wanted.remove(name)
            if not wanted:
                break
        if wanted:
            print(f"{body} · fehlt in {args.assets} · {', '.join(sorted(wanted))}", file=sys.stderr)
            missing = True
    return int(missing)


if __name__ == "__main__":
    sys.exit(main())
