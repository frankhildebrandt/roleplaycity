"""A cropped poplin shirt under a V-neck vest and a fitted tucked roll-neck pullover."""

import argparse
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from coats.notions import Panel
from complexion import fade
from dresses.shell import loops, unit
from gltf import normals
from hansekontor.base import fitted
from hansekontor.collars import leaf
from hansekontor.pattern import Shirt, fall
from layers_mesh import Model
from source import OUTPUT
from street.shirts import blank, finish, openings_and_hem
from tops.cuts import Cut, openings
from tops.edges import fit
from tops.sewing import sew
from tops.tailor import cuff
from tops.volume import collar as roll
from underwear.block import Block
from underwear.build import pack
from underwear.panels import BAND, CLOTH, SKIN, STITCH


HEM = 133
VEST = 178


def poplin(block):
    """Blouse out the lower sleeve above its fitted cuff. The front tail clears a waistband pushed up in a seat."""
    cut = Cut("vneck", round(1000 * (block.shoulder - block.hip) - HEM), 78, 22, 79, 0, 1.88, 5, 6, 8)
    piece = blank(block, cut)
    v = piece.values
    x, y = abs(v["x"]), v["y"]
    v["neck"], _ = openings(cut, v["x"], y, v["back"])
    v["free"] = np.maximum(v["waistHeight"] - HEM, x - 226)
    v["wrist"] = wrist = np.maximum(cuff(piece.points, block.model.joints, cut.sleeve), 194 - x)
    sleeve = fade(176, 230, x)
    puff = fade(29, 86, wrist) * (3 + 3.5 * fade(225, 75, wrist))
    gather = 2.2 * np.cos(0.103 * wrist + 0.026 * x) * fade(194, 75, wrist)
    hem = fade(75, 0, v["free"])
    tail = 10 * hem * fade(208, 144, x)
    lift = (puff + gather * fade(39, 54, wrist)) * sleeve + tail
    v["outer"] += (0.001 * lift)[:, None] * v["normal"]
    v["outer"][:, 2] -= 0.014 * hem * fade(0.5, 0, v["back"]) * fade(150, 90, x)
    v["clothNormal"] = normals(v["outer"], piece.faces)
    for edge in ("neck", "wrist", "free"):
        piece.cut(v[edge], SKIN)
    return piece


def vest(piece):
    """Trace the ribbed armholes and the deeper V on the actual shirt, sharing all cut weights."""
    v = piece.values
    x, y, back = abs(v["x"]), v["y"], v["back"]
    throat = np.maximum(x - 88, (1.58 * x - 151 - y) * 0.54)
    collar = throat + back * (np.maximum(x - 83, -y - 39) - throat)
    armhole = 148 + 31 * fade(-26, -151, y) - x
    v["vest"] = np.minimum.reduce((collar, armhole, v["waistHeight"] - VEST))
    piece.cut(v["vest"], STITCH)
    piece.binding(v["vest"], 15, BAND)
    piece.binding(v["waistHeight"] - VEST, 29, BAND)
    return (piece.material == CLOTH) | (piece.material == BAND)


def overlay(shell, piece, keep):
    """Lift the knit off the poplin and sew its outer edge back to the exact shirt seam."""
    v = piece.values
    ids, tops = np.unique(piece.faces[keep], return_inverse=True)
    thickness = 0.006 + 0.002 * fade(12, 0, v["vest"][ids])
    values = shell.rows[0][ids]
    values[:, :3] += thickness[:, None] * unit(v["clothNormal"][ids])
    outer = shell.add(values)
    shell.panel(outer[tops], piece.material[keep, None])
    for edge in loops(tops):
        shell.band(ids[edge], outer[edge], BAND)
    shell.bindings.append((ids, outer))


def collar(shell, shoulder):
    """Roll two pointed leaves over the V and pin the visible buttons below the open throat."""
    front, back = Panel(shell, shoulder), Panel(shell, shoulder, back=True)
    start = len(shell.trim)
    leaf(front, back, 42, 110, 50, rise=25, role=STITCH)
    for i in range(start, len(shell.trim)):
        shell.trim[i] = np.full_like(shell.trim[i], 3)
    front.tape([(0, 83), (0, 143)], 17, STITCH, 2)
    for level in (93, 128):
        front.stud(0, level, 5, 5)


def college(block):
    piece = poplin(block)
    keep = vest(piece)
    shell = openings_and_hem(piece, block.model, tilt=np.deg2rad(28))
    shell.trim[0] = np.full_like(shell.trim[0], STITCH)
    overlay(shell, piece, keep)
    collar(shell, block.shoulder)
    visible = ~keep[piece.material >= CLOTH]
    shell.faces[0] = shell.faces[0][visible]
    shell.trim[0] = shell.trim[0][visible]
    finish(block, "College", piece, shell)


def vinyl(block):
    """Tuck the rib knit inside the skirt and let the sleeves gather above the wrist bones."""
    drop = round(1000 * (block.shoulder - block.hip) - 25)
    cut = Cut("knit", drop, -14, -25, 72, 0, 1.94, 7, 6, 33)
    piece = fitted(block, cut, free_hem=True)
    shirt = Shirt(cut, 32, 3, None, gather=3, tucked=True)
    fall(piece, shirt, block.hip)
    v = piece.values
    del v["underShirt"]
    piece.binding(v["neck"], cut.binding, BAND)
    piece.binding(v["arm"], shirt.cuff, STITCH)
    piece.binding(v["hem"], cut.hem, STITCH)
    fit(piece, cut)
    shell = sew(piece, block.model)
    start = len(shell.trim)
    roll(shell, "bell", block.shoulder)
    for i in range(start, len(shell.trim)):
        shell.trim[i] = np.full_like(shell.trim[i], BAND)
    finish(block, "Vinyl", piece, shell)


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    block = Block(model)
    college(block)
    vinyl(block)
    pack(model.library)
    path = output / f"street-college-{body}.glb"
    model.library.save(path)
    print(f"{path}: {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
