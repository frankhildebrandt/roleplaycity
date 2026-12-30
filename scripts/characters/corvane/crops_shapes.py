"""Seams, inlays and windows of the cropped tops. Distances in millimetres."""

import numpy as np

from complexion import fade
from tops.cuts import shirt_front, torn_neck
from underwear.panels import BAND, CLOTH, SKIN, STITCH
from underwear.shifts import WAFFLE

from .soft_pattern import densify, line, tidy
from .lounge_shapes import front, raglan  # noqa: F401

# Slits start below the bust. Each row lists the height and the half width.
FRONT_SLITS = tuple((-246 - 29 * i, 62 - 5 * i) for i in range(5))
BACK_SLITS = tuple((-217 - 29 * i, 72 - 4 * i) for i in range(6))
UNDERBUST = -206


def ribs(piece):
    piece.seam(piece.values["hem"] - 22, 2.5)
    piece.seam(piece.values["neck"] - 16, 2.5)


def stitched(piece):
    for name, depth in (("hem", 15), ("neck", 17), ("arm", 15)):
        piece.seam(piece.values[name] - depth, 2)


def stays(piece):
    """Shape a corset waist with a pair of curved seams, front and back."""
    v = piece.values
    curve = np.interp(-v["y"], [60, 190, 330, 400], [112, 99, 62, 56])
    line(piece, abs(v["x"]) - curve, 5, BAND, keep=lambda v: v["y"] < -58)


def bandeau(piece):
    """Close the open front with a bandeau in the second cloth and edge both fronts."""
    v = piece.values
    v["open"] = np.maximum(shirt_front(v["x"], v["y"]), front(v))
    piece.cut(piece.values["open"], BAND)
    piece.binding(piece.values["open"], 6, STITCH)


def torn(piece):
    """Show the bralette in the second cloth between the slipped neckline and its own edge."""
    tidy(piece)
    v = piece.values
    v["slipped"] = torn_neck(v["x"], v["y"])
    piece.cut(piece.values["slipped"], BAND)
    piece.seam(piece.values["slipped"] - 3, 5, STITCH)


def cups(piece):
    """Set two crocheted triangles above a broad band. A plain backing fills the gap between them."""
    v = piece.values
    v["band"] = np.maximum(-v["y"] + UNDERBUST, -400)
    piece.seam(v["band"], 6, STITCH)
    v = piece.values
    v["gap"] = np.maximum(np.maximum(abs(v["x"]) - 0.40 * (-v["y"] - 74), front(v)), v["band"] + 3)
    piece.cut(piece.values["gap"], BAND)
    piece.seam(np.where(piece.values["band"] < 0, piece.values["gap"], 1000), 5, STITCH)
    piece.cut(-piece.values["band"], WAFFLE)


def slit(v, height, half, back):
    """Describe one slit with round ends that is negative inside and stays on its own half of the body."""
    reach = np.hypot(np.maximum(0, abs(v["x"]) - half + 8), v["y"] - height) - 8
    return np.maximum(reach, 200 * ((1 - v["back"] if back else v["back"]) - 0.4))


def ladder(piece):
    """Cut slits into the belly and the back and draw the bars between them close to the skin."""
    v = piece.values
    calm = fade(-196, -232, v["y"]) + v["back"] * fade(-90, -120, v["y"])
    near = np.minimum(1, calm)[:, None] * fade(150, 105, abs(v["x"]))[:, None] * fade(-412, -384, v["y"])[:, None]
    v["outer"] += near * (piece.points + 0.0016 * v["normal"] - v["outer"])
    for back, rows in ((False, FRONT_SLITS), (True, BACK_SLITS)):
        for height, half in rows:
            densify(piece, lambda: abs(slit(piece.values, height, half, back)), 16)
            piece.values["slit"] = slit(piece.values, height, half, back)
            piece.cut(piece.values["slit"], SKIN)
            piece.binding(piece.values["slit"], 3, STITCH)
            piece.values["neck"] = np.minimum(piece.values["neck"], piece.values["slit"])


def mesh(piece):
    """Frame the lined cups with a band below the bust and two seams towards the sides."""
    v = piece.values
    piece.seam(v["y"] - UNDERBUST, 9, BAND)


def underbust(piece):
    v = piece.values
    piece.seam(v["y"] - UNDERBUST - 0.10 * abs(v["x"]) * (1 - v["back"]), 15, BAND)
    v = piece.values
    curve = abs(v["x"]) - np.interp(-v["y"], [20, 110, 206], [40, 74, 66])
    line(piece, curve, 4, STITCH, keep=lambda v: (v["y"] > UNDERBUST) & (v["back"] < 0.4))
