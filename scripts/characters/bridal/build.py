"""Bake Linden's wedding gowns using the same adult bind poses as dresses/build.py."""

import argparse
from dataclasses import replace
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from bridal import bodices
from bridal.cuts import CUTS
from bridal.couture import wings
from bridal.details import decorate
from bridal.skirt import Gown
from bridal.trims import puffs
from dresses.bindings import finish
from dresses.bodice import Bodice
from dresses.lining import hemline
from dresses.shell import Shell
from layers_mesh import Model
from source import OUTPUT
from underwear.block import Block
from underwear.build import pack


# Reuse the fitted shoulder, sleeve and neckline seams of the main wardrobe.
BODICES = {
    "dawn": "sundress", "pleats": "punk", "swan": "swan", "garden": "cabana", "pearl": "ruche",
    "cloud": "dirndl", "plume": "plume", "confetti": "confetti", "eclipse": "gothic",
    "ruff": "knit", "wings": "revers",
}


def share_pivots(library):
    """All gowns on this body use the same two joint heights at every cloth vertex."""
    doc = library.document
    pivots = []
    for mesh in doc["meshes"]:
        if "Trim" in mesh["name"]:
            continue
        uv = mesh["primitives"][0]["attributes"]["TEXCOORD_0"]
        view = doc["bufferViews"][doc["accessors"][uv]["bufferView"]]
        pivots.append((view, view["byteLength"]))
    longest, size = max(pivots, key=lambda item: item[1])
    start = longest["byteOffset"]
    for view, length in pivots:
        offset = view["byteOffset"]
        assert library.binary[offset:offset + length] == library.binary[start:start + length]
        view.update(byteOffset=start, byteLength=size)
    pack(library)
    for view, length in pivots:
        view["byteLength"] = length


def bake(gender, height, output):
    model = Model(gender, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting mesh CC0 MakeHuman"
    bodice = Bodice(model)
    block = Block(model)
    for number, cut in CUTS.items():
        shell = Shell()
        if cut.style in BODICES:
            top = replace(cut, style=BODICES[cut.style])
            waist, edges = bodice.sew(shell, top, number)
            finish(model, shell, edges, top)
            if cut.style in ("garden", "cloud"):
                puffs(model, shell, edges[1:], cut.style == "cloud")
        else:
            waist = bodices.sew(block, shell, cut, number)
        skirt = Gown(model, cut, shell.rows[0][waist])
        hem = skirt.sew(shell, waist)
        ornament = wings(model, shell, edges[1:]) if cut.style == "wings" else None
        ornament = decorate(shell, model, cut) or ornament
        hemline(shell, hem)
        shell.export(model, f"dress{number}", draped=True, sparse_detail=True)
        if ornament:
            ornament.export(model, f"dressOrnament{number}", draped=True, sparse_detail=True)
    path = output / f"bridal-{gender}.glb"
    share_pivots(model.library)
    model.library.save(path)
    print(f"{path}: {len(CUTS)} gowns, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
