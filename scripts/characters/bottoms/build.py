"""Bake the adult trousers from the local CC0 source already used by layers.py."""

import argparse
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from bottoms import denim, drapery, sport, street, tailoring, utility, work
from bottoms.cuts import CUTS, EXTRA, JEANS
from bottoms.pattern import Pattern
from bottoms.sewing import garment, sew
from bottoms.volume import drape
from dresses.pack import compact
from layers_mesh import Model
from source import OUTPUT
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import LEGS


def decorate(shell, pattern, index, cut):
    """Dress each new cut once and keep the original overlapping sets of details."""
    if index in EXTRA:
        if cut.style in JEANS:
            denim.decorate(shell, pattern, cut)
        elif cut.style in ("utility", "field", "zipoff", "visibility"):
            utility.decorate(shell, pattern, cut)
        else:
            tailoring.decorate(shell, pattern, cut)
        return
    if index <= 11 or cut.style == "chute":
        sport.decorate(shell, pattern, cut)
    if 12 <= index <= 17:
        street.decorate(shell, pattern, cut)
    if cut.style in ("fitter", "paint", "guild"):
        work.decorate(shell, pattern, cut)
    drapery.decorate(shell, pattern, cut)


def bake(body, height, output, cuts, prefix):
    """Keep each cut in one draw call and export the exposed leg skin only for cropped hems."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    pattern = Pattern(Block(model))
    for index, cut in cuts.items():
        piece = pattern.cut(cut)
        drape(pattern, piece, cut)
        shell = sew(piece, model, cut, folded=index in EXTRA)
        decorate(shell, pattern, index, cut)
        garment(shell, model, f"bottom{index}", piece.values.get("smooth"))
        if cut.cropped:
            skin(piece, model, f"bottomLegs{index}", LEGS)
    compact(model.library)
    path = output / f"{prefix}-{body}.glb"
    model.library.save(path)
    print(f"{path}  {len(cuts)} cuts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--extra-only", action="store_true", help="Only rebuild cuts 25–50")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for body, height in (("male", 1.81), ("female", 1.70)):
        if not args.extra_only:
            bake(body, height, args.output, CUTS, "bottoms")
        bake(body, height, args.output, EXTRA, "bottoms-extra")
