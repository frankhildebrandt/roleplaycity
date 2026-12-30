"""Pegelzug swim blocks. The exposed waist and ankle loops match the released separates."""

from typing import NamedTuple

import numpy as np

from bottoms.pattern import Pattern
from complexion import fade
from gltf import normals
from kaje.trousers import outseam
from layers_mesh import relax
from swimwear.build import fabric
from swimwear.cuts import Cut, lower
from swimwear.hems import swim_shell
from swimwear.tailor import EDGE
from underwear.block import Block
from underwear.finish import prepare, skin
from underwear.panels import BAND, LEGS, SKIN, STITCH
from underwear.weights import stride

from . import surf


class Swim(NamedTuple):
    style: str
    rise: int
    outside: int
    inside: int
    band: int
    hem: int
    ease: int
    thickness: float


# Heights are relative to the hip. The long cuffs scale with the thigh of each rig.
CUTS = {
    16: Swim("start", 69, -11, -146, 17, 7, 0, 1.4),
    17: Swim("tower", 111, -103, -161, 41, 12, 1, 1.6),
    18: Swim("crawl", 65, -193, -214, 25, 16, 3, 1.5),
    19: Swim("turn", 81, -385, -405, 27, 24, 0, 1.7),
    20: Swim("spa", 78, -252, -270, 37, 10, 17, 1.5),
    21: Swim("reef", 63, -319, -341, 31, 12, 27, 1.5),
    22: Swim("current", 86, -435, -449, 43, 16, 35, 1.8),
    23: Swim("outrigger", 99, -344, -370, 48, 21, 4, 2.6),
}


def openings(piece, cut):
    """Raise the sailor's back, cut a small V at the resort hem and scoop the surf scallops."""
    v = piece.values
    rear = fade(-0.035, 0.030, piece.points[:, 2])
    v["rear"] = rear
    if cut.style == "outrigger":
        v["rise"] += 23 * rear
    if cut.style == "reef":
        v["leg"] -= 63 * np.exp(-(v["flank"] / 48)**2) * fade(0, 0.038, v["along"]) + 10 * (1 - rear)
    elif cut.style == "spa":
        v["leg"] -= np.maximum(0, 24 - 1.6 * abs(v["flank"])) * fade(0, 0.038, v["along"])
    elif cut.style == "current":
        v["leg"] -= 28 * (1 - rear) * fade(102, 190, v["side"])
    piece.cut(v["leg"], LEGS)
    piece.cut(v["rise"], SKIN)
    piece.binding(v["rise"], cut.band, BAND)
    piece.binding(v["leg"], cut.hem, EDGE if cut.style in ("tower", "reef", "outrigger") else STITCH)


def panels(piece, style):
    """Expose the actual panel boundaries to the contrast dye, even on a plain fabric."""
    v = piece.values
    x, h, back = v["side"], v["h"], v["rear"]
    if style == "start":
        centre = x - 55 - 0.18 * h
        piece.seam(np.maximum(centre, 105 * (back - 0.25)), 5, EDGE)
    elif style == "tower":
        piece.cut(132 + 0.15 * h - x, EDGE)
    elif style == "crawl":
        v["sweep"] = x - np.interp(h, [-230, -126, -52, 65], [143, 162, 124, 155]) - 17 * back
        piece.seam(v["sweep"], 18, EDGE)
    elif style == "turn":
        v["fin"] = np.interp(h, [-401, -262, -135, 80], [182, 135, 151, 174]) - x - 13 * back
        piece.seam(v["fin"] - 8, 4, STITCH)
        piece.cut(v["fin"], EDGE)
    elif style == "spa":
        outseam(piece, v["flank"], ((0, 5, EDGE),))
    elif style == "reef":
        outseam(piece, v["flank"] + 22 * np.sin(h / 79), ((0, 26, EDGE),))
    elif style == "current":
        v["yoke"] = -h - 89 + 0.39 * x + 172 * (1 - back)
        piece.cut(v["yoke"], EDGE)
    elif style == "outrigger":
        v["seat"] = np.maximum(110 * (0.53 - back), -h - 227 + 0.59 * x)
        piece.seam(v["seat"], 6, EDGE)
        piece.cut(v["seat"], BAND)


def shape(piece, pattern, cut):
    """Taper woven legs toward the inseam and stop loose fabric just below the fitted fly.
    Tight trunks return to the skin at both ends so that no ledge remains."""
    v = piece.values
    x, _, z = piece.points.T
    normal = v["normal"]
    room = cut.ease * fade(26, -193, v["h"]) * fade(15, 80, v["side"])
    if cut.ease < 4:
        room *= fade(0, 60, v["leg"])
    if cut.style in ("spa", "reef", "current"):
        cx, cz = pattern.axis(-v["h"] / (1000 * pattern.scale))
        angle = np.arctan2(abs(x) - cx, cz - z)
        room *= 1 + 0.10 * np.cos(5 * angle + v["h"] / 86)
        lap = fade(-128, -242, v["h"]) * fade(0.10, 0.84, np.cos(angle))
        room -= lap * np.maximum(0, room - 8)
        seat = fade(-13, -110, v["h"]) * fade(-317, -132, v["h"]) * np.exp(-(x / 0.098)**2)
        v["outer"][:, 1] -= 0.0007 * cut.ease * seat
    if cut.style == "outrigger":
        room += 3.5 * fade(5, -12, v["seat"]) * fade(0, 60, v["rise"])
    room += 0.75 * (fade(cut.band + 2, cut.band - 2, v["rise"]) + fade(cut.hem + 2, cut.hem - 2, v["leg"]))
    v["outer"] += (0.001 * room)[:, None] * normal
    v["clothNormal"] = normals(v["outer"], piece.faces)


def bake(model):
    """Keep the original swim pair IDs and the independent neoprene mesh 21 reserved."""
    block = Block(model)
    pattern = Pattern(block)
    for slot, cut in CUTS.items():
        piece = block.piece(block.legs)
        lower(piece, block, Cut(cut.style, 0, 0, 0, 0, 0, cut.rise, cut.outside, cut.inside))
        stride(piece, block)
        prepare(piece, block, lower=True, thickness=cut.thickness / 1000)
        v = piece.values
        v["outer"] = piece.points + relax(v["outer"] - piece.points, piece.faces, 3)
        cx, cz = pattern.axis(-v["h"] / (1000 * pattern.scale))
        v["along"] = abs(piece.points[:, 0]) - cx
        v["flank"] = 75 * np.arctan2(piece.points[:, 2] - cz, np.maximum(0.006, v["along"]))
        openings(piece, cut)
        panels(piece, cut.style)
        shape(piece, pattern, cut)
        shell = swim_shell(piece, model, cut.style)
        surf.finish(shell, pattern, cut.style)
        mesh = slot + 6
        fabric(shell, model, piece, mesh, "swimBottom")
        skin(piece, model, f"swimBottomTrim{mesh}")
        skin(piece, model, f"swimBottomLegs{mesh}", LEGS)
