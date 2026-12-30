"""Seams and folds of the pyjama bottoms. Depth runs down from the hip and side across the outer seam, in mm."""

import numpy as np

from complexion import fade
from kaje.trousers import outseam
from underwear.panels import BAND, STITCH
from underwear.shifts import INSERT, WAFFLE


def plain(piece, cut):
    pass


def ribbed(piece, cut):
    """Give knitted cuffs the colour of the waistband."""
    v = piece.values
    cuff = v["hem"][piece.faces].mean(axis=1) < cut.hem
    piece.material[cuff & (piece.material == STITCH)] = BAND


def piped(piece, cut):
    outseam(piece, piece.values["side"], ((0, 5, BAND),))
    piece.seam(piece.values["hem"] - 46, 5, BAND)


def johns(piece, cut):
    """Join the pouch and the seat of the long johns with two curved seams."""
    ribbed(piece, cut)
    v = piece.values
    inner = np.interp(v["d"], [-90, 0, 90, 190, 420, 860], [58, 62, 74, 62, 40, 24])
    v["pouch"] = v["along"] * 1000 + inner
    piece.seam(np.where(v["rear"] < 0.6, v["pouch"], 1000), 4)


def striped(piece, cut):
    ribbed(piece, cut)
    outseam(piece, piece.values["side"], ((-12, 10, BAND), (4, 9, BAND)))


def lumber(piece, cut):
    v = piece.values
    outseam(piece, v["side"], ((0, 4, STITCH),))
    v = piece.values
    piece.seam(v["d"] + 0.25 * v["x"] - 64 + 220 * (1 - v["rear"]), 5)


def bordered(piece, cut):
    for offset, width in ((22, 6), (38, 13), (54, 4)):
        piece.seam(piece.values["hem"] - offset, width, BAND)


def wrapped(piece, cut):
    """Edge the lap that crosses the left thigh like a wrap skirt."""
    v = piece.values
    left = piece.points[:, 0] > 0
    lap = np.interp(v["d"], [-100, 40, 330, 650], [-46, -40, -20, 14])
    piece.seam(np.where(left & (v["rear"] < 0.44), v["along"] * 1000 - lap, 1000), 11, BAND)


def petals(piece, cut):
    outseam(piece, piece.values["side"], ((0, 8, BAND),))


def contour(piece, cut):
    """Inset a contrast flank that narrows towards the waist."""
    v = piece.values
    width = np.interp(v["d"], [-110, 0, 150, 290], [16, 24, 42, 58])
    v["flank"] = np.where(v["along"] > -0.01, abs(v["side"]) - width, 60)
    piece.seam(v["flank"], 4)
    piece.cut(piece.values["flank"], INSERT)


def court(piece, cut):
    piece.seam(piece.values["hem"] - 44, 12, BAND)


def pressed(piece, cut):
    """Stitch a raised seam down the front of both wide legs."""
    v = piece.values
    piece.seam(np.where(v["rear"] < 0.5, v["along"] * 1000 + 4, 1000), 4)


def boxer(piece, cut):
    piece.seam(piece.values["hem"] - 24, 9, BAND)


def breton(piece, cut):
    piece.seam(piece.values["hem"] - 20, 4)


def meshed(piece, cut):
    """Sweep two knitted panels around the thigh and the calf."""
    v = piece.values
    sweep = 0.75 * v["along"] * 1000
    v["upper"] = np.maximum(150 - v["d"] - sweep, v["d"] + sweep - 236)
    v["lower"] = np.maximum(520 - v["d"] + sweep, v["d"] - sweep - 640)
    for name in ("upper", "lower"):
        piece.seam(piece.values[name], 4)
        piece.cut(piece.values[name], WAFFLE)


def embroidered(piece, cut):
    for offset, width in ((14, 5), (26, 10), (40, 5), (58, 3)):
        piece.seam(piece.values["hem"] - offset, width, BAND)


def flat(piece, cut):
    pass


def gathered(piece, cut):
    """Pucker the cloth above and below the elastic in even vertical folds."""
    v = piece.values
    x, _, z = piece.points.T
    angle = np.arctan2(x, -z - 0.025)
    area = fade(cut.band + 92, cut.band - 4, v["rise"]) * fade(0, 14, v["rise"])
    pucker = 0.0022 + 0.0024 * np.cos(34 * angle + 0.006 * v["d"])
    v["outer"] += (pucker * area)[:, None] * v["normal"]


def turned(piece, cut):
    """Fold the hem up into a cuff that stands off the leg."""
    v = piece.values
    if cut.style != "city":
        gathered(piece, cut)
    v["outer"] += (0.005 * fade(cut.hem + 3, cut.hem - 3, v["hem"]))[:, None] * v["normal"]


def fluttered(piece, cut):
    """Let the short circular leg swing out in scallops."""
    gathered(piece, cut)
    v = piece.values
    radial = around(piece)
    area = fade(150, 0, v["hem"]) * fade(0.006, 0.055, abs(piece.points[:, 0]))
    wave = np.cos(9 * v["arc"])
    v["outer"] += (area * (0.012 + 0.004 * wave))[:, None] * radial
    v["outer"][:, 1] += area * 0.002 * wave


def around(piece):
    """Store the angle around each thigh and return the direction away from its axis."""
    v = piece.values
    x, _, z = piece.points.T
    middle = 0.085 * np.sign(x)
    radial = np.column_stack((x - middle, np.zeros_like(x), z + 0.030))
    radial /= np.linalg.norm(radial, axis=1, keepdims=True) + 1e-9
    v["arc"] = np.arctan2(radial[:, 0] * np.sign(x), -radial[:, 2])
    return radial


def bloomed(piece, cut):
    """Pouch the full leg over its narrow gathered cuff."""
    gathered(piece, cut)
    v = piece.values
    around(piece)
    pouch = np.exp(-((v["hem"] - cut.hem - 40) / 44)**2) * fade(0.012, 0.070, abs(piece.points[:, 0]))
    v["outer"] += (pouch * (0.004 + 0.004 * np.cos(14 * v["arc"])))[:, None] * v["normal"]
    v["outer"][:, 1] -= 0.012 * pouch


def folded(piece, cut):
    """Let the turned-down waistband of the yoga flares rest on the hips."""
    v = piece.values
    edge = 74 + 16 * np.cos(np.arctan2(piece.points[:, 0], -piece.points[:, 2] - 0.025))
    v["outer"] += (0.0045 * fade(edge + 2, edge - 3, v["rise"]))[:, None] * v["normal"]
