"""Bake the 26 Nordsteg jackets from the local CC0 fitting blocks, menswear first."""

import argparse
from functools import partial
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from coats.open_front import layer
from costumes.pack import compact
from garments import dense
from layers_mesh import Model
from nordsteg.cuts import CUTS
from nordsteg.pattern import tailor
from source import OUTPUT
from underwear.block import Block


def pack(library):
    """Fit the cylindrical grain into one UV tile and share the atlas and aligned morph indices."""
    doc = library.document
    for mesh in doc["meshes"]:
        primitive, = mesh["primitives"]
        primitive["material"] = 0
        uv = dense(doc, library.binary, primitive["attributes"]["TEXCOORD_0"])
        uv[:] = uv * 0.5 + [0.5, 1]
    for name in ("materials", "textures", "images"):
        doc[name] = doc[name][:1]
    doc["materials"][0]["name"] = "Nordsteg"
    compact(library, {}, len(doc["bufferViews"]))


def bake(body, height, output):
    """Keep each open shell and its trim together in one skinned mesh."""
    model = Model(body, height)
    block = Block(model)
    library = model.library
    doc = library.document
    doc["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    for index, (cut, gap, fit, thickness, panels, trim) in CUTS.items():
        layer(block, index, cut, gap, fit=fit, thickness=thickness,
              paneling=partial(tailor, panels=panels, block=block), finish=partial(trim, gap=gap))
    pack(library)
    path = output / f"coats-nordsteg-{body}.glb"
    library.save(path)
    print(f"{path}: {len(doc['meshes'])} cuts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    for rig, stature in (("male", 1.81), ("female", 1.70)):
        bake(rig, stature, options.output)
