"""Kantwasser leg blocks. All pattern measurements are in millimetres."""

import numpy as np

from bottoms.cuts import Cut
from bottoms.night_patterns import HELD
from bottoms.volume import drape
from complexion import fade
from underwear.panels import BAND, BUTTON, CLOTH, STITCH
from workshop import trousers

from . import pockets


CUTS = {
    65: (Cut("oilskin", 869, 83, 43, 22, 38, (21, 33, 39, 38, 55), 3), pockets.auction),
    66: (Cut("buoy", 850, 78, 38, 16, 25, (16, 28, 33, 26, 34), 5), pockets.rescue),
    67: (Cut("marlene", 840, 88, 41, 46, 22, (19, 28, 31, 32, 49), 2), pockets.radio),
    68: (Cut("gaiter", 822, 80, 39, 28, 13, (12, 16, 14, 14, 12), 2), pockets.ridge),
    69: (Cut("mural", 877, 71, 34, 29, 68, (29, 44, 54, 51, 61), 6), pockets.writer),
    70: (Cut("inspection", 833, 77, 42, 51, 25, (18, 30, 27, 21, 18), 4), pockets.customs),
    9: (Cut("ring", 341, 108, 78, 13, 35, (26, 43, 53, 0, 0), 5), pockets.boxer),
}


def outseam(piece, strip, bands):
    """Keep side stripes out of the inseam, including the two curved vents on the trunks."""
    v = piece.values
    v["track"] = strip
    inner = v["along"][piece.faces].mean(axis=1) < 0
    piece.material[inner & (piece.material == CLOTH)] = HELD
    for offset, width, role in bands:
        piece.seam(v["track"] - offset, width, role)
    piece.material[piece.material == HELD] = CLOTH


def reinforce(piece, start, end, slope, width):
    """Inset a doubled knee without changing the hinge weights at either corner."""
    v = piece.values
    side = 1000 * v["along"]
    v["shield"] = np.maximum.reduce((start - v["d"] + slope * side, v["d"] - end + 0.18 * side,
                                     abs(side) - width, 105 * (v["rear"] - 0.34)))
    piece.seam(v["shield"], 5)
    piece.seam(v["shield"] + 11, 3)


def inlays(piece, style):
    """Cut transverse reinforcements, curved side stripes and ankle bindings into the leg."""
    v = piece.values
    if style == "oilskin":
        reinforce(piece, 290, 574, -0.62, 57)
        piece.cut(v["shield"], BAND)
        outseam(piece, v["side"] - 12, ((0, 29, BAND), (-23, 5, STITCH)))
    elif style == "buoy":
        v["slope"] = v["d"] + 0.27 * abs(v["along"]) * 1000
        for depth in (589, 681):
            piece.seam(v["slope"] - depth, 39, BAND)
            piece.seam(v["slope"] - depth - 25, 4)
        piece.cut(v["hem"] - 101, BAND)
        reinforce(piece, 350, 515, 0.39, 51)
    elif style == "marlene":
        piece.seam(v["hem"] - 54, 4, BAND)
    elif style == "gaiter":
        reinforce(piece, 338, 493, -0.44, 46)
        v["guard"] = 535 - v["d"] + 0.19 * v["along"] * 1000
        piece.seam(v["guard"] - 11, 7)
        piece.cut(v["guard"], BAND)
    elif style == "mural":
        reinforce(piece, 182, 539, 0.15, 64)
        piece.seam(v["d"] + 0.33 * v["x"] - 93 + 170 * (1 - v["rear"]), 6)
        outseam(piece, v["side"], ((-3, 5, STITCH), (6, 3, STITCH)))
    elif style == "inspection":
        piece.seam(v["hem"] - 60, 12, BAND)
        for sign in (-1, 1):
            piece.seam(v["d"] - 440 - sign * (77 - 285 * v["along"]), 5)
    elif style == "ring":
        strip = v["side"] + 15 - 19 * np.sin(v["d"] / 96)
        outseam(piece, strip, ((-21, 23, BUTTON), (11, 11, BUTTON), (25, 4, STITCH)))
        piece.seam(v["hem"] - 23, 8, BUTTON)
        piece.seam(v["rise"] - 86, 6, BUTTON)


def fit(pattern, piece, cut):
    """Use a relaxed lap for work cloth and a sharply pressed front for the studio trousers."""
    inlays(piece, cut.style)
    blocks = {"oilskin": "visibility", "buoy": "fitter", "mural": "patchwork",
              "inspection": "utility", "ring": "galley"}
    drape(pattern, piece, cut._replace(style=blocks.get(cut.style, cut.style)))
    v = piece.values
    if cut.style == "ring":
        x, _, z = piece.points.T
        angle = np.arctan2(x, -z - 0.025)
        gather = (0.003 + 0.0026 * np.cos(30 * angle + 0.008 * v["d"])) * fade(195, 91, v["rise"])
        v["outer"] += gather[:, None] * v["normal"]
    elif cut.style == "gaiter":
        ripple = 0.003 * np.sin(0.077 * v["guard"]) * fade(-182, -65, v["guard"]) * fade(0, -38, v["guard"])
        v["outer"] += ripple[:, None] * v["normal"]


def bake(model):
    trousers.bake(model, CUTS, fit=fit)
