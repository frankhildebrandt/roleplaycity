"""Bake the Tidenbruch shirts and undershirts into a shared pair of adult libraries."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from coats.notions import Panel
from layers_mesh import Model
from separates.underwear_layers import vest
from source import OUTPUT
from tops.sewing import garment, sew
from tops.shift_details import decorate
from tops.shift_patterns import TOPS, VESTS, tailor
from underwear.mannequin import shirt_block
from underwear.build import pack
from underwear.finish import skin


def bake(body, height, output):
    """Reuse the same bind pose for the visible skin and every layer in this collection."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = shirt_block(model)
    for index, cut in TOPS.items():
        piece = tailor(block, index, cut)
        shell = sew(piece, model, cut)
        decorate(index, Panel(shell, block.shoulder), Panel(shell, block.shoulder, back=True))
        garment(model, f"top{index}", shell, piece)
        skin(piece, model, f"topTrim{index}")
    for index, cut in VESTS.items():
        vest(block, index, tailor(block, index, cut))
    pack(model.library)
    path = output / f"tops-shift-{body}.glb"
    model.library.save(path)
    print(f"{path}: {len(TOPS)} tops, {len(VESTS)} undershirts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
