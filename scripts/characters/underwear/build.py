"""Bake the adult separates from the same local CC0 source as layers.py."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from quantize import quantize
from underwear import bras, briefs, finish, hems, mannequin, notions, shifts, ties, waist, weights
from underwear.block import Block
from underwear.panels import CLOTH, LEGS


def pack(library):
    """Share one zero-filled span across different lengths of blank detail and UV attributes."""
    data = memoryview(library.binary)
    blank = []
    for view in library.document["bufferViews"]:
        start, length = view["byteOffset"], view["byteLength"]
        if not any(data[start:start + length]):
            blank.append((view, length))
    longest, size = max(blank, key=lambda item: item[1], default=(None, 0))
    for view, _ in blank:
        view["byteOffset"], view["byteLength"] = longest["byteOffset"], size
    compact(library)
    for view, length in blank:
        view["byteLength"] = length


def bake(gender, height, output, collection=False):
    """Keep the original shared arms and waist bridges in the first library only."""
    model = Model(gender, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    if not collection:
        finish.skin(block.piece(block.arms), model, "arms", CLOTH)
        finish.waist(block)
    mannequin.fit_cups(block)
    for index, cut in (shifts.TOPS if collection else bras.CUTS).items():
        piece = block.piece(block.torso)
        finish.prepare(piece, block)
        bras.tailor(piece, block, cut)
        if collection:
            shifts.detail(piece, block, cut)
        finish.skin(piece, model, f"torso{index}")
        notions.attach(piece, cut.style)
        finish.garment(piece, model, f"bra{index}")
        if cut.style in bras.HALTERS:
            ties.tie(piece, block).export(f"braTrim{index}")
    for key in mannequin.BUST_TARGETS:
        block.values.pop(key, None)
    for index, cut in (shifts.BOTTOMS if collection else briefs.CUTS).items():
        piece = block.piece(block.legs)
        weights.stride(piece, block)
        finish.prepare(piece, block, cut.ease, lower=True)
        briefs.tailor(piece, block, cut)
        if collection:
            shifts.detail(piece, block, cut)
        hems.loosen(piece, cut.ease)
        finish.skin(piece, model, f"waist{index}")
        finish.skin(piece, model, f"legs{index}", LEGS)
        if index == 5:
            # Keep the chart continuous beyond the opaque edge for higher leg openings.
            finish.skin(piece, model, "inkLining", lining=True)
        notions.attach(piece, cut.style)
        hems.garment(piece, model, f"briefs{index}")
    if not collection:
        mannequin.export(block)
        mannequin.export_bare(block)
        waist.export(block)
    prefix = "underwear-shifts" if collection else "underwear"
    path = output / f"{prefix}-{gender}.glb"
    if gender == "female" and not collection:
        quantize(model.library, preserve_seams=True)
    pack(model.library)
    model.library.save(path)
    print(f"{path}  {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--shifts", action="store_true", help="Build just the work, punk and club collection")
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    for body, height in (("male", 1.81), ("female", 1.70)):
        bake(body, height, options.output, options.shifts)
