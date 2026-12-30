"""Bake five denim cuts and one in leather with their exposed pockets, leg skin and layered waistbands."""

import argparse
from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from bottoms.cuts import Cut
from bottoms.insets import split
from bottoms.pattern import Pattern
from bottoms.sewing import garment, sew
from bottoms.volume import drape
from complexion import fade
from dresses.pack import compact
from dresses.shell import unit
from layers_mesh import Model
from source import OUTPUT
from street import denim, distress, leather, sag
from underwear.block import Block
from underwear.finish import skin
from underwear.panels import BAND, CLOTH, LEGS


SHORTS = Cut("raw", 179, 74, 34, 3, 4, (16, 13, 0, 0, 0), 2)
JEANS = Cut("high", 853, 103, 39, 3, 5, (6, 8, 10, 8, 14), 1)
RIPPED = Cut("torn", 872, 75, 38, 4, 9, (11, 12, 14, 14, 21), 2)
LOW = Cut("low", 878, 14, 41, 5, 38, (21, 21, 18, 24, 37), 3)
MINI = Cut("mini", 185, 56, 32, 3, 5, (13, 11, 0, 0, 0), 1)
HIDE = Cut("hide", 853, 72, 36, 3, 4, (4, 5, 7, 6, 10), 1)
HIGH = (JEANS, RIPPED, HIDE)


class Denim(Pattern):
    """Use physical waistband measurements on either rig and scale leg lengths to the knee."""

    def blank(self, cut):
        piece = super().blank(cut)
        v = piece.values
        x, y, _ = piece.points.T
        dip = 14 if cut.cropped else 7
        v["rise"] = 1000 * (self.hip - y) + cut.rise - dip * (1 - v["rear"]) * np.exp(-(x / 0.089)**2)
        if cut == SHORTS:
            slope = fade(0.008, 0.179, abs(x))
            wash = 3 * np.sin(x * 217) + 2 * np.sin(0.22 * v["side"] + x * 124)
            v["hem"] += wash - slope * (80 - 51 * v["rear"]) + 12 * v["rear"]
        elif cut == MINI:
            v["hem"] += 12 * v["rear"] - 35 * fade(0.023, 0.175, abs(x))
            v["rise"] += 125 * x
        return piece

    def legs(self, cut):
        """Follow the rising outer edge, keeping the two inserts separate at the crotch."""
        piece = self.blank(cut)
        v = piece.values
        limit = 146 - 121 * fade(0.021, 0.147, abs(piece.points[:, 0]))
        piece.cut(np.maximum(v["hem"] - 64, limit - 1000 * (self.hip - piece.points[:, 1])), LEGS)
        x, _, z = piece.points.T
        cx, cz = self.axis(v["d"])
        tuck = 0.14 * fade(0, 50, v["hem"])
        x += tuck * (np.sign(x) * cx - x)
        z += tuck * (cz - z)
        return piece

    def cut(self, cut):
        """Keep all sewn-in lines on the panel so they bend exactly with the denim."""
        piece = super().cut(cut)
        v = piece.values
        piece.material[piece.material == BAND] = CLOTH
        for line in (4, cut.band - 4, cut.band + 2):
            piece.seam(v["rise"] - line, 2)
        piece.binding(v["rise"], cut.band, BAND)
        inner = v["along"][piece.faces].mean(axis=1) < 0
        piece.material[inner & (piece.material == CLOTH)] = -4
        for offset in (-3, 3):
            piece.seam(v["side"] - offset, 2)
        piece.material[piece.material == -4] = CLOTH
        piece.seam(v["d"] + 0.22 * v["x"] - (69 if cut != LOW else 111) + 220 * (1 - v["rear"]), 2.5)
        if cut != SHORTS:
            piece.seam(v["hem"] - 12, 2)
        if cut == LOW:
            for depth in (*range(371, 525, 11), *range(645, 857, 10)):
                split(piece, v["d"] - depth)
        if cut == RIPPED:
            distress.openings(piece)
        return piece


def fit(pattern, piece, cut):
    """Clear the hip under the bare midriff on low and short cuts. High waists keep the close block."""
    drape(pattern, piece, cut._replace(style="puddle") if cut == LOW else cut)
    if cut in HIGH:
        return
    v = piece.values
    x, y, z = piece.points.T
    radial = unit(np.column_stack((x, np.zeros_like(y), z + 0.026)))
    waist = fade(-0.109, -0.024, y - pattern.hip)
    ease = 0.016 if cut == LOW else 0.008
    gap = ((v["outer"] - piece.points) * radial).sum(axis=1)
    v["outer"] += (waist * np.maximum(0, ease - gap))[:, None] * radial
    if cut == LOW:
        sag.crease(pattern, v)


def make(pattern, name, cut):
    model = pattern.model
    piece = pattern.cut(cut)
    fit(pattern, piece, cut)
    shell = sew(piece, model, cut, folded=True)
    (leather if cut == HIDE else denim).details(shell, pattern, cut)
    rise = sag.ELASTIC if cut == LOW else None
    if cut.cropped:
        if cut == SHORTS:
            distress.fray(shell, pattern)
            distress.pockets(pattern, cut)
        skin(piece, model, name + "Legs", LEGS)
    elif cut == RIPPED:
        distress.unpick(shell, pattern)
        distress.legs(pattern, cut)
    if cut in (LOW, MINI):
        sag.waist(pattern, cut, piece)
    garment(shell, model, name, rise=rise)


def bake(body, height, output):
    model = Model(body, height)
    model.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting helper CC0 MakeHuman"
    pattern = Denim(Block(model))
    for name, cut in (("Shorts", SHORTS), ("Jeans", JEANS), ("Ripped", RIPPED), ("Low", LOW), ("Mini", MINI),
                      ("Hide", HIDE)):
        make(pattern, "street" + name, cut)
    compact(model.library)
    path = output / f"street-bottoms-{body}.glb"
    model.library.save(path)
    print(f"{path}  6 cuts, {path.stat().st_size / 2**20:.2f} MiB")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    directory = parser.parse_args().output
    directory.mkdir(parents=True, exist_ok=True)
    bake("male", 1.81, directory)
    bake("female", 1.70, directory)
