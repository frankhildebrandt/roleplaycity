"""Steinkamm. City rainwear, cotton drill, an alpine shell and a shearling pilot jacket."""

import numpy as np

from coats.atelier_parts.folds import turnups
from coats.baltic_parts.panels import hemline, reshape
from coats.rider_parts.panels import hem
from coats.shift_parts.panels import zip_track
from complexion import fade
from needlework import FACING, piping, pocket
from trade.trim import snap
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .marks import cairn
from .pattern import fold_line, gather
from .trim import buckle, buttons, collar, flap, lapel, slider, welt


def trench(piece, cut):
    """Raise the storm shield over the back and the right chest above a deep kick vent."""
    v = piece.values
    hem(piece, cut, 121 * v["back"] * fade(47, 0, abs(v["x"])))
    piece.seam(v["wrist"] - 66, 23, BAND)
    piece.seam(v["y"] - 284 - 410 * v["arm"], 35, BAND)
    storm = v["y"] + 0.21 * abs(v["x"]) - 148 + 208 * (1 - v["back"]) * (v["x"] < 0)
    fold_line(piece, storm, 4, 6)


def cloudbank(front, back, gap):
    """Thread a belted double front through short keepers beneath buttoned epaulettes."""
    profile = [(-61, 105), (-29, 129), (13, 144), (33, 108),
               (47, 139), (84, 112), (116, 88), (151, 66)]
    for s in (-1, 1):
        lapel(front, s, gap, profile, CLOTH)
        piping(front, [(s * 134, -36), (s * 176, -16)], 20, BAND, 2.8)
        snap(front, s * 147, -30, 5, 4.7)
        for x, y in ((98, 153), (83, 242), (80, 331), (90, 417)):
            snap(front, s * x, y, 8, 2.1, FACING)
        welt(front, (s * 152, 343), (s * 115, 446), 22)
        piping(front, [(s * 125, 258), (s * 125, 312)], 13, CLOTH, 4.6)
        piping(back, [(s * 103, 262), (s * 103, 315)], 15, CLOTH, 5)
    buckle(front, 84, 284, 40, 35, 5.3)
    cairn(back, 0, 103)


def raglan(piece, cut):
    """Sew the long rain sleeves directly to the neck and taper the back pleat into a vent."""
    v = piece.values
    hem(piece, cut, 157 * v["back"] * fade(39, 0, abs(v["x"])))
    piece.seam(abs(v["x"]) - 117 - 0.44 * np.minimum(127, v["y"]), 3.2)
    piece.seam(v["gap"] - 27, 2.4)
    pleat = np.exp(-(v["x"] / 32)**2) * v["back"] * fade(36, 290, v["y"])
    reshape(piece, pleat[:, None] * [0, 0, 0.009])


def mist(front, back, gap):
    """Expose just the collar button above the fly and set two slanted rain pockets."""
    collar(front, gap, span=131, length=77)
    buttons(front, gap, (73,), 8, FACING, 12)
    for y in np.linspace(155, 482, 5):
        piping(front, [(65, y), (74, y)], 2.5, STITCH, 1.7)
    for s in (-1, 1):
        welt(front, (s * 142, 306), (s * 89, 428), 13)
        piping(back, [(s * 12, 118), (s * 12, 300), (s * 18, 535)], 2.2, STITCH)
    cairn(back, 0, 78)


def field(piece, cut):
    """Cinch the waist below a pleated back and reinforce the gauntlet ends."""
    v = piece.values
    zip_track(piece)
    piece.seam(v["wrist"] - 56, 4, FACING)
    piece.seam(v["y"] - 284 - 410 * v["arm"], 14, BAND)
    body = fade(0.47, 0.06, v["arm"]) * fade(16, 77, v["gap"])
    folds = 0.006 * np.cos(0.119 * v["x"]) * np.exp(-((v["y"] - 298) / 64)**2)
    reshape(piece, (folds * body)[:, None] * v["clothNormal"])
    hemline(piece, 24 * v["back"] - 23 * fade(123, 183, abs(v["x"])))


def timberline(front, back, gap):
    """Space two compact breast pockets and two longer bellows pockets around the drawcord."""
    slider(front, gap, 452)
    for s in (-1, 1):
        pocket(front, s * 111, 106, 65, 103)
        flap(front, s * 111, 100, 68, 23, 8, CLOTH)
        pocket(front, s * 112, 335, 82, 130)
        flap(front, s * 112, 331, 84, 29, 10)
        piping(back, [(s * 104, 51), (s * 84, 213), (s * 102, 269)], 6, BAND, 2)
        snap(front, s * 82, 287, 5.5, 2.1)
    cairn(back, 0, 106)


def hardshell(piece, cut):
    """Sweep the yoke into jointed sleeves and leave the seat longer than the harness front."""
    v = piece.values
    v["shield"] = v["y"] - 81 - 0.37 * (abs(v["x"]) - 117)
    piece.cut(v["shield"] - 6, BUTTON)
    piece.cut(v["shield"], FACING, BUTTON)
    zip_track(piece)
    elbow = abs(v["along"] - 272) - 74 - 305 * v["outer"][:, 2]
    piece.cut(np.maximum(elbow, 75 - 100 * v["arm"]), FACING)
    hemline(piece, 72 * v["back"] - 6 * (1 - v["back"]))


def traverse(front, back, gap):
    """Keep both map pockets above the climbing belt and crimp the hood drawcords."""
    slider(front, gap, 334)
    for s in (-1, 1):
        welt(front, (s * 130, 113), (s * 87, 264), 12, zippered=True)
        piping(front, [(s * 95, -7), (s * 88, 55)], 4.5, BAND, 3)
        snap(front, s * 88, 48, 5.5, 4.1)
    cairn(front, 107, 316)
    piping(back, [(-131, 322), (-102, 355), (0, 380), (102, 355), (131, 322)], 4, BAND, 2.3)


def shearling(piece, cut):
    """Join the hides with dark tapes above a deep, softly rolled waistband."""
    v = piece.values
    zip_track(piece)
    piece.seam(v["hem"] - cut.hem - 5, 9, FACING)
    piece.seam(v["y"] - 173 + 0.26 * abs(v["x"]) + 96 * v["arm"], 8, FACING)
    gather(piece, cut, 7, 9)
    hemline(piece, 13 * v["back"] - 14 * fade(151, 178, abs(v["x"])))


def frost(front, back, gap):
    """Roll both cuffs and secure the wide fleece collar with twin leather throat straps."""
    turnups(front, 51, 7)
    profile = [(-65, 105), (-44, 136), (-13, 152), (35, 148),
               (64, 134), (94, 107), (113, 81)]
    for s in (-1, 1):
        lapel(front, s, gap, profile, BAND)
        welt(front, (s * 135, 255), (s * 82, 366), 19)
        piping(back, [(s * 107, 118), (s * 89, 280), (s * 113, 414)], 9, FACING, 2.1)
        for y in (8, 42):
            piping(front, [(s * 88, y), (s * 134, y + 6)], 17, FACING, 6.4)
            if s > 0:
                buckle(front, 99, y + 2, 20, 19, 8.3)
            else:
                snap(front, -96, y + 1, 4, 7.6)
    slider(front, gap, 397)
    cairn(back, 0, 96)
