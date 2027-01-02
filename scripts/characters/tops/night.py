"""Bake the two additional nightlife libraries without rewriting a released garment."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from layers_mesh import Model
from quantize import quantize
from source import OUTPUT
from tops.night_details import decorate
from tops.night_patterns import CUTS, tailor
from tops.sewing import garment, sew
from tops.waists import variants
from underwear.mannequin import shirt_block
from underwear.build import pack
from underwear.finish import skin
from underwear.waist import Pattern


def bake(body, height, output):
    """Keep the original skin and fabric slots while sharing blank attribute data."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = shirt_block(model)
    for index, cut in CUTS.items():
        piece = tailor(block, cut)
        shell = sew(piece, model, cut)
        decorate(shell, block, cut.style, piece)
        garment(model, f"top{index}", shell, piece, flat_trim=True)
        skin(piece, model, f"topTrim{index}")
        if cut.drop < 400:
            variants(piece, block, Pattern(block), index)
    if body == "female":
        quantize(model.library, preserve_seams=True)
    pack(model.library)
    path = output / f"tops-night-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(CUTS)} tops, {path.stat().st_size / 2**20:.3f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
