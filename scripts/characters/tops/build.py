"""Bake the adult tops from the local CC0 inputs used by the shared layers."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from layers_mesh import Model
from quantize import quantize
from source import OUTPUT
from tops.cuts import CUTS, FASHION
from tops.details import decorate
from tops.sewing import garment, sew
from tops.tailor import tailor
from tops.waists import variants
from underwear.mannequin import shirt_block
from underwear.build import pack
from underwear.finish import skin
from underwear.waist import Pattern


LIBRARIES = {"tops": CUTS, "tops-mode": FASHION}


def bake(body, height, output, library="tops"):
    """Bake the cloth and its matching exposed skin from one set of cut edges."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = shirt_block(model)
    pattern = Pattern(block)
    cuts = LIBRARIES[library]
    for index, cut in cuts.items():
        piece = tailor(block, cut, free_hem=library == "tops-mode")
        shell = sew(piece, model, cut)
        decorate(shell, block, cut, piece)
        garment(model, f"top{index}", shell, piece, flat_trim=True)
        skin(piece, model, f"topTrim{index}")
        if cut.drop < 400:
            variants(piece, block, pattern, index)
    if body == "female":
        quantize(model.library, preserve_seams=True)
    pack(model.library)
    path = output / f"{library}-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(cuts)} tops, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--library", choices=LIBRARIES, help="Build just this collection")
    options = parser.parse_args()
    options.output.mkdir(parents=True, exist_ok=True)
    for library in ([options.library] if options.library else LIBRARIES):
        bake("male", 1.81, options.output, library)
        bake("female", 1.70, options.output, library)
