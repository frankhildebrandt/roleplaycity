"""Federkai · roll-up sleeves, dress bib, camp collar and crossover service shirt."""

import numpy as np

from dresses.shell import loops, unit
from needlework import FACING, applique, piping
from tops.cuts import Cut
from tops.facings import ribbon
from underwear.panels import BAND, STITCH

from .collars import leaf, upright
from .details import nib, placket, pocket
from .pattern import Shirt


def rolled(piece):
    """Build the turn of a double fold into the sleeve just below the elbow."""
    v = piece.values
    roll = np.exp(-((v["arm"] - 36) / 17)**2)
    outer = np.clip((abs(v["x"]) - 245) / 42, 0, 1)
    v["outer"] += (0.008 * roll * outer)[:, None] * v["clothNormal"]
    piece.cut(v["arm"] - 52, STITCH)


def tabs(front):
    """Run each roll tab up the forearm from the frontmost point of its own cuff."""
    points = front.shell.rows[0]
    for edge in loops(front.shell.faces[0]):
        ring = points[edge, :3]
        if abs(ring[:, 0].mean()) < 0.25:
            continue
        tip = ring[ring[:, 2].argmin(), :2]
        up = unit(np.array([-np.sign(tip[0]), 1.12]))
        path = tip + np.linspace(0.103, 0.026, 9)[:, None] * up
        front.surface.tape(path, 0.016, FACING, 0.005)
        front.surface.button(*path[-1], 0.005, 0.006)


def tap(front, back):
    """Lift the tumbler sleeve clear of the glass, leaving one slim chest pocket."""
    upright(front, 29)
    tabs(front)
    placket(front, 8, 382, 6, width=17, role=BAND)
    pocket(front, -86, 107, 71, 83, slope=10)
    nib(back, 0, 84)


def bib(piece):
    """Taper a pleated dress front under the wing collar."""
    v = piece.values
    edge = abs(v["x"]) - np.interp(-v["y"], [0, 171, 224, 252], [91, 87, 62, 0])
    piece.cut(np.maximum(edge, 120 * (v["back"] - 0.34)), BAND)


def bow(front):
    """Gather two silk loops into a raised central wrap, with a ridge down each wing."""
    for side in (-1, 1):
        t = np.linspace(0, 1, 7)
        x = side * (7 + 57 * t)
        width = 8 + 19 * np.sin(t * 1.8)
        top = front.xy(np.column_stack((x, 18 - width)))
        bottom = front.xy(np.column_stack((x, 18 + width)))
        lift = 0.012 + 0.005 * np.sin(t * np.pi)
        a, b = front.surface.pin(top, lift), front.surface.pin(bottom, lift)
        if side > 0:
            a, b = b, a
        ribbon(front.shell, a, b, 0.003, FACING, ridge=0.005)
    applique(front, [(-12, 4), (-11, 33)], [(12, 4), (11, 33)], FACING, 23, 4)


def ice(front, back):
    """Set a black bow under the turned wings, then fasten the bib with small studs."""
    upright(front, 24)
    leaf(front, back, -21, 21, 46, rise=32)
    bow(front)
    placket(front, 37, 368, 6, width=18)
    for side in (-1, 1):
        for x in (29, 48, 67):
            front.tape([(x * side, 45), (x * side, 186), ((x - 6) * side, 225 - x / 2)], 3, STITCH, 2.5)


def cuban(front, back):
    """Cut the revere back from a broad, flat point and leave the lower button undone."""
    leaf(front, back, 19, 58, 103, rise=14, role=BAND)
    placket(front, 109, 435, 4, width=19)
    for side in (-1, 1):
        front.tape([(side * 106, 91), (side * 92, 178), (side * 81, 390)], 5, BAND, 2.4)
    nib(front, -64, 144)
    back.tape([(-134, 64), (0, 98), (134, 64)], 9, BAND, 2.3)


def overlap(piece):
    """Trace the lower panel along the bias and lift the opposite hem clear of the bar."""
    v = piece.values
    diagonal = v["x"] + 0.70 * (v["y"] + 107)
    piece.cut(np.maximum(diagonal, 150 * (v["back"] - 0.4)), FACING)


def bitters(front, back):
    """Fold one shawl facing over the other and anchor the overlap with two toggles."""
    leaf(front, back, 49, 88, 72, rise=14, role=BAND)
    line = [(-87, 50), (-23, 112), (48, 180), (107, 248), (114, 371)]
    piping(front, line, 22, BAND, 3.7)
    for x, y in ((88, 227), (110, 272)):
        front.tape([(x - 24, y), (x + 22, y - 4)], 10, STITCH, 5.2)
        front.stud(x + 15, y - 4, 5.2, 6.6)
    back.tape([(-119, 266), (0, 289), (119, 266)], 21, BAND, 3.2)
    nib(back, 0, 87)


SHIRTS = {
    80: Shirt(Cut("tap", 441, -9, -23, 75, 0, 1.28, 12, 0, 0), 43, 13, tap, rolled, 9, True),
    81: Shirt(Cut("wing", 448, -17, -34, 72, 0, 0.57, 10, 4, 0), 24, 10, ice, bib, tucked=True),
    82: Shirt(Cut("lapel", 457, 105, -14, 89, 0, 0.78, 16, 8, 10), 22, 18, cuban, gather=8),
    83: Shirt(Cut("surplice", 449, 99, -10, 87, 0, 1.49, 11, 13, 9), 34, 14, bitters, overlap),
}
