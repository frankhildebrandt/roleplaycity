"""Fit pleats and flexible reinforcements directly into the weighted trouser surface."""

import numpy as np

from complexion import fade
from dresses.shell import unit
from gltf import normals
from underwear.panels import BAND, CLOTH


def split(piece, distance):
    """Insert a fold line without changing the material on either side."""
    temporary = -5
    piece.cut(distance, temporary)
    piece.material[piece.material == temporary] = CLOTH


def press(piece):
    """Preserve the uncut surface normal where a fold fades out on the thigh."""
    v = piece.values
    faces = piece.faces[piece.material >= 0]
    flat = normals(v["outer"], faces)
    v["outer"][:, 2] -= 0.012 * v["press"]
    v["smooth"] = unit(v["smooth"] + normals(v["outer"], faces) - flat)


def pleats(piece, cut):
    """Split the front along each fold so the depth can fall to zero without a raised edge."""
    v = piece.values
    wide = cut.style in ("marlene", "culotte")
    length = 308 if wide else 174 if cut.style == "city" else 222
    width = 29 if wide else 14
    v["smooth"] = normals(v["outer"], piece.faces[piece.material >= 0])
    front = (v["rear"][piece.faces].mean(axis=1) < 0.4) & (v["d"][piece.faces].mean(axis=1) < length)
    held = -4
    piece.material[~front & (piece.material == CLOTH)] = held
    v["press"] = np.zeros_like(v["d"])
    for offset in ((70,) if wide else (44, 84)):
        v["axis"] = v["x"] - offset - 0.18 * v["d"]
        for edge in (-width, 0, width):
            split(piece, v["axis"] - edge)
        weight = fade(-5, 23, v["rise"] - cut.band) * fade(length - 22, 15, v["d"]) * fade(0.18, 0, v["rear"])
        v["press"] += weight * np.maximum(0, 1 - abs(v["axis"]) / width)
    piece.material[piece.material == held] = CLOTH
    press(piece)


def knees(piece, style):
    """Keep the entire reinforcement, including its double-stitched border, on the bent knee."""
    v = piece.values
    top = 295 if style == "carpenter" else 349
    v["shield"] = np.maximum.reduce((top - v["d"], v["d"] - 543, 70 * (v["arc"] - 0.84)))
    piece.seam(v["shield"], 8)
    if style == "visibility":
        piece.cut(v["shield"], BAND)


def patchwork(piece):
    """Join staggered denim remnants at an angle across the front, back and side of each leg."""
    v = piece.values
    left = piece.points[:, 0] < 0
    d = v["d"] + v["along"] * 285 * np.where(left, 1, -1)
    front = abs((d - np.where(left, 242, 363) + 146) % 292 - 146) - 72
    back = abs(d - np.where(left, 413, 554)) - 92
    ends = np.maximum(161 - v["d"], v["d"] - 765)
    v["remnant"] = np.maximum(ends, np.minimum(np.maximum(front, 70 * (v["arc"] - 0.97)),
                                               np.maximum(back, 70 * (1.66 - v["arc"]))))
    piece.seam(v["remnant"], 7)
    piece.cut(v["remnant"], BAND)
