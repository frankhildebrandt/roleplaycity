"""Cut the panels before draping so fabric, bindings and folds share every moving edge."""

import numpy as np

from bottoms import insets
from bottoms.night_patterns import HELD
from bottoms.volume import drape
from complexion import fade
from gltf import normals
from kaje.trousers import outseam
from underwear.panels import BAND, CLOTH, STITCH


# Origins at the top of each pleat, direction of opening, length and depth.
PLEATS = {
    "type": ((47, 86), 1, 257, 12),
    "gurkha": ((77,), -1, 209, 15),
    "fishtail": ((59,), 1, 294, 10),
    "garden": ((65,), -1, 171, 10),
}


def press(piece, cut):
    """Press a sloping fold with a steep return and a broad face, fading out above the knee."""
    v = piece.values
    starts, turn, length, depth = PLEATS[cut.style]
    v["smooth"] = normals(v["outer"], piece.faces[piece.material >= 0])
    front = (v["rear"][piece.faces].mean(axis=1) < 0.4) & (v["d"][piece.faces].mean(axis=1) < length)
    piece.material[~front & (piece.material == CLOTH)] = HELD
    v["press"] = np.zeros_like(v["d"])
    for start in starts:
        v["axis"] = turn * (v["x"] - start - 0.14 * v["d"])
        for edge in (-23, 0, 9):
            insets.split(piece, v["axis"] - edge)
        amount = fade(-2, 24, v["rise"] - cut.band) * fade(length - 18, 19, v["d"]) * fade(0.26, 0, v["rear"])
        v["press"] += amount * np.interp(v["axis"], [-23, 0, 9], [0, depth / 12, 0])
    piece.material[piece.material == HELD] = CLOTH
    insets.press(piece)


def reinforcement(piece, start, end, width, slope, inset):
    """Move the elbow of each knee panel away from the flexion line."""
    v = piece.values
    x, d = v["along"] * 1000, v["d"]
    v["shield"] = np.maximum.reduce((start - d + slope * x, d - end + 0.3 * abs(x),
                                      abs(x) - width, 105 * (v["rear"] - 0.35)))
    piece.seam(v["shield"], 5)
    if inset:
        piece.cut(v["shield"], BAND)


def inlays(piece, cut):
    """Sew hip yokes, articulated knees, saddle inserts and side gores into the base mesh."""
    v, style = piece.values, cut.style
    if style in ("grind", "saddle", "concrete", "mend"):
        slope = 0.47 if style == "saddle" else 0.23
        piece.seam(v["d"] + slope * v["x"] - 91 + 210 * (1 - v["rear"]), 4)
    if style in ("crank", "crag", "boulder"):
        v["gusset"] = v["x"] + 0.55 * abs(v["d"] - 142) - (44 if style == "crank" else 54)
        piece.seam(v["gusset"], 3)
    if style in ("sheet", "crank"):
        v["seat"] = np.maximum(18 - 1000 * piece.points[:, 2], v["d"] - 169 + 0.45 * v["x"])
        piece.cut(v["seat"], BAND)
    if style == "gala":
        outseam(piece, v["side"] + 6, ((0, 18, BAND), (16, 3, STITCH)))
    elif style == "rider":
        reinforcement(piece, 348, 534, 48, -0.46, True)
    elif style == "mend":
        offset = np.where(piece.points[:, 0] > 0, 257, 516)
        v["patch"] = np.maximum(abs(v["d"] - offset - 620 * v["along"]) - 80, 90 * (v["rear"] - 0.49))
        piece.cut(v["patch"], BAND)
    elif style == "pool":
        reinforcement(piece, 209, 557, 65, 0.13, False)
    elif style == "bowl":
        outseam(piece, v["side"] + 55 * np.sin((v["d"] - 41) / 226), ((0, 6, STITCH),))
    elif style == "sheet":
        reinforcement(piece, 319, 508, 52, 0.62, False)
    elif style == "spark":
        reinforcement(piece, 285, 706, 57, -0.69, True)
    elif style in ("enamel", "crag"):
        lean = -1 if style == "crag" else 1
        for sign in (-1, 1):
            piece.seam(v["d"] - 439 + sign * (77 + lean * 510 * v["along"]), 5)
    elif style == "lock":
        piece.seam(v["d"] - 641 - 0.35 * v["x"], 27, BAND)
    elif style == "gust":
        side = 18 + 45 * np.sin((v["d"] - 326) / 143)
        outseam(piece, v["side"] + side, ((0, 38, BAND),))
    elif style == "gate":
        piece.seam(v["hem"] - 28 - 0.12 * piece.points[:, 0] * 1000, 6, BAND)


DRAPE = {
    "sling": "utility", "grind": "patchwork", "pool": "carpenter", "bowl": "barrel",
    "spark": "visibility", "lock": "fitter", "flax": "palazzo", "switch": "sweat",
    "gust": "chute", "concrete": "field", "jetty": "field", "boulder": "galley",
}


def shape(pattern, piece, cut):
    """Keep cuffs off the instep and catch the extra seat volume in the two side seams."""
    inlays(piece, cut)
    drape(pattern, piece, cut._replace(style=DRAPE.get(cut.style, cut.style)))
    v, style = piece.values, cut.style
    x, _, z = piece.points.T
    cx, cz = pattern.axis(v["d"])
    angle = np.arctan2(abs(x) - cx, cz - z)
    d, hem = v["d"], v["hem"]
    if style in ("ledger", "type", "gala", "gurkha", "fishtail", "garden"):
        line = np.exp(-(np.sin(angle) / 0.20)**2) * fade(78, 195, d)
        v["outer"][:, 2] -= 0.008 * np.cos(angle) * line
    if style in ("type", "gurkha", "pool", "avenue", "garden", "crank"):
        turn = fade(cut.hem + 2, cut.hem - 3, hem)
        v["outer"] += (0.004 * turn)[:, None] * v["normal"]
    if style == "crank":
        v["outer"][:, 1] += 0.017 * fade(87, 0, hem) * (x > 0)
    if style in ("ledger", "gala", "mend", "shore", "gable", "saddle", "grind"):
        boot = fade(77, 0, hem) * (1 - v["rear"])
        v["outer"][:, 1] += (0.024 if style == "saddle" else 0.015) * boot
        heel = fade(117, 0, hem) * np.maximum(0, -np.cos(angle))
        v["outer"][:, 2] += 0.011 * heel
    if style == "fishtail":
        peak = np.interp(v["x"], [0, 44, 131], [-10, 23, 0])
        v["backEase"][:, 1] += 0.001 * peak * v["rear"] * fade(67, 0, v["rise"])
    if style in ("switch", "flax", "race", "gust"):
        gather = 0.003 * (1 + np.cos(22 * np.arctan2(x, -z) + 0.012 * d))
        v["outer"] += (gather * fade(167, 53, v["rise"]))[:, None] * v["normal"]
    if style in PLEATS:
        press(piece, cut)
