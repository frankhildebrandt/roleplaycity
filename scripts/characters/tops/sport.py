"""Club jersey, ventilated running shirt and full-zip training jacket."""

import numpy as np

from dresses.applique import Surface
from dresses.details import line
from underwear.panels import BAND, BUTTON, STITCH

from .hardware import eyelet, sail


def inserts(piece, style):
    """Follow the raglan curve and cut opaque knitted inserts into the side panels."""
    v = piece.values
    if style == "jersey":
        piece.seam(v["arm"] - 31, 8, BAND)
        piece.seam(v["arm"] - 45, 4, BAND)
        slope = v["y"] + 1.26 * (abs(v["x"]) - 97)
        piece.seam(slope, 19, BAND)
    elif style == "run":
        piece.seam(v["y"] + 82 + 0.39 * v["x"], 8, BAND)
        piece.seam(v["y"] + 94 + 0.39 * v["x"], 4, BUTTON)
        edge = np.interp(v["y"], [-445, -302, -218, -128], [130, 99, 121, 160])
        piece.cut(edge - abs(v["x"]), STITCH)
    else:
        piece.seam(v["arm"] - 53, 8, BAND)
        chevron = v["y"] + 131 - 0.34 * abs(v["x"])
        piece.seam(chevron, 36, BAND)
        piece.seam(v["y"] + 163 - 0.34 * abs(v["x"]), 6, BAND)


def number(shell, shoulder):
    """Project the number onto the outward-facing triangles of the back panel."""
    back = Surface(shell, back=True)
    for a, b in (((-77, 149), (-41, 118)), ((-42, 110), (-42, 263)),
                 ((-69, 261), (-13, 261)), ((3, 119), (86, 119)), ((76, 115), (19, 266))):
        x, y = line(a, b, 13).T
        path = np.column_stack((x * 0.001, shoulder - y * 0.001))
        back.tape(path, 0.021, BAND, 0.005)


def zip_front(front, shoulder, style):
    """Set the pull tab proud of the zip tape and insert the slanted pocket openings."""
    jacket = style == "track"
    start = shoulder - 0.020
    end = shoulder - (0.445 if jacket else 0.182)
    path = line([0, start], [0, end], 38 if jacket else 18)
    front.tape(path, 0.019 if jacket else 0.012, STITCH, 0.004)
    front.tape(path, 0.004, BAND, 0.006)
    eyelet(front, 0, start - 0.037, 0.008, 0.011)
    front.tape(line([0, start - 0.027], [0, start - 0.008], 4), 0.008, BUTTON, 0.010)
    if jacket:
        for side in (-1, 1):
            slot = line([side * 0.121, shoulder - 0.276], [side * 0.078, shoulder - 0.382])
            front.tape(slot, 0.013, STITCH)
            front.tape(line(slot[0], slot[-1], 9), 0.004, BAND, 0.006)
            front.button(*slot[0], 0.006, 0.008)


def decorate(front, shoulder, style):
    if style == "jersey":
        number(front.shell, shoulder)
        sail(front, 0.082, shoulder - 0.114)
    else:
        zip_front(front, shoulder, style)
