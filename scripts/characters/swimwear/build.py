"""Bake the adult swim collection from the local CC0 rig and fitting block used by layers.py."""

import argparse
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import layers_drape
from dresses.pack import compact
from dresses.shell import drape_pivots, unit
from gltf import normals
from layers_mesh import Model
from source import OUTPUT
from underwear.block import Block
from underwear.finish import export, skin, targets
from underwear.panels import CLOTH, LEGS

from swimwear import panels
from swimwear.cuts import CUTS
from swimwear.details import collar, decorate
from swimwear.hems import swim_shell
from swimwear.skirt import drape
from swimwear.tailor import EDGE, tailor


def fabric(shell, model, piece, number, prefix="swim", *, draped=False):
    """Keep normals and morphs continuous where the printed panels meet the solid binding."""
    rows = np.vstack(shell.rows)
    faces = np.vstack(shell.faces)
    roles = np.vstack(shell.trim)[:, 0]
    points = rows[:, :3]
    deltas = {key: rows[:, 3*i:3*i+3] for i, key in enumerate(targets(piece, model), 1)}
    smooth = normals(points, np.vstack(shell.faces + 3 * shell.outside))
    smooth[:len(piece.points)] = unit(piece.values["clothNormal"])
    lace = np.zeros(len(rows))
    lace[:len(piece.points)] = piece.values.get("lace", 0)
    edge = roles == EDGE
    weights = rows[:, 3 * (len(deltas) + 1):]
    pivots = drape_pivots(model) if draped else None
    motion = layers_drape.motion(shell, points)
    for name, selected in ((prefix, ~edge), (prefix + "Edge", edge)):
        masks = np.where(edge[selected], CLOTH, roles[selected])
        export(model, f"{name}{number}", faces[selected], masks, points, weights, deltas, smooth, lace,
               pivots=pivots, drape=motion)


def bake(body, height, output):
    """Share the exact neck, wrist and ankle seams of the two existing adult rigs."""
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    for index, cut in CUTS.items():
        piece = tailor(block, cut)
        panels.suits(piece, cut.style)
        panels.bikinis(piece, cut.style)
        panels.beach(piece, cut.style)
        panels.neoprene(piece, block, cut.style)
        shell = swim_shell(piece, model, cut.style)
        if cut.style == "dress":
            drape(shell, model, index)
        if cut.style in ("shorty", "surf"):
            collar(shell, block.shoulder)
        decorate(shell, block, cut)
        fabric(shell, model, piece, index, draped=cut.style == "dress")
        skin(piece, model, f"swimTrim{index}")
        if cut.style != "dress":
            skin(piece, model, f"swimLegs{index}", LEGS)
    path = output / f"swimwear-{body}.glb"
    compact(model.library)
    model.library.save(path)
    print(f"{path}: {len(CUTS)} outfits, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
