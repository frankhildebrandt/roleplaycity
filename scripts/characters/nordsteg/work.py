"""Spillholz. Lightweight shirting, workshop twill and jackets for the rail yard."""

import numpy as np

from coats.atelier_parts.folds import turnups
from coats.baltic_parts.panels import hemline, reshape
from coats.shift_parts.panels import zip_track
from complexion import fade
from needlework import FACING, piping, pocket
from trade.trim import snap
from underwear.panels import BAND, BUTTON, STITCH

from .marks import square
from .pattern import fold_line, gather
from .trim import buttons, collar, flap, slider, welt


def shirttail(piece, cut):
    """Raise the side seams and roll the loose sleeves back above the wrist opening."""
    v = piece.values
    piece.seam(v["hem"] - cut.hem - 4, 1.8)
    fold_line(piece, v["y"] - 66 - 0.0007 * v["x"]**2 + 160 * (1 - v["back"]), 2, 2)
    hemline(piece, 18 * v["back"] - 42 * fade(102, 175, abs(v["x"])))


def blueprint(front, back, gap):
    """Divide the patch pocket with a pencil slot and fit a loop below the back yoke."""
    collar(front, gap, span=126, length=57)
    buttons(front, gap, np.linspace(54, 449, 6), 5, BAND)
    turnups(front, 39, 6)
    pocket(front, 111, 108, 67, 87, 4)
    piping(front, [(99, 110), (99, 188)], 1.9, STITCH, 4.3)
    piping(front, [(91, 94), (91, 109)], 6, BUTTON, 2.4)
    square(front, -109, 136)
    piping(back, [(-15, 72), (-12, 97), (12, 97), (15, 72)], 5, BAND, 2.8)


def straight(piece, cut):
    """Leave a square skirt below the hip and reinforce each elbow with a curved panel."""
    v = piece.values
    elbow = (v["along"] - 256) / 75
    outside = (v["outer"][:, 2] - 0.028) / 0.041
    piece.cut(45 * (elbow**2 + outside**2 - 1 + 4 * (1 - v["arm"])), FACING)
    piece.seam(v["wrist"] - cut.cuff - 5, 2.7)
    piece.seam(v["hem"] - cut.hem - 7, 2.3)
    hemline(piece, -14 * fade(75, 4, v["gap"]) * (1 - v["back"]))


def joiner(front, back, gap):
    """Three tool pockets sit below a small rounded collar and five copper buttons."""
    collar(front, gap, span=122, length=39, role=BAND)
    buttons(front, gap, np.linspace(70, 446, 5), 7.2)
    pocket(front, 109, 121, 71, 93)
    for side in (-1, 1):
        pocket(front, side * 111, 298, 88, 130, -side * 7)
        piping(back, [(side * 92, 48), (side * 84, 191), (side * 87, 327)], 2.4, STITCH)
    piping(front, [(-119, 300), (-119, 426)], 3, FACING, 4.4)
    square(back, 0, 61)


def waistband(piece, cut):
    """Shorten the front over a work belt and pinch two action pleats into the back."""
    v = piece.values
    zip_track(piece)
    v["pleat"] = abs(v["x"]) - 103 - 0.035 * v["y"]
    for level in (-9, 9):
        piece.seam(v["pleat"] + level + 144 * (1 - v["back"]), 2.4)
    depth = v["back"] * fade(270, 130, v["y"]) * fade(0.55, 0.18, v["arm"])
    rise = np.exp(-(v["pleat"] / 17)**2) * depth
    reshape(piece, (0.006 * rise)[:, None] * v["clothNormal"])
    hemline(piece, 9 * v["back"] - 7 * (1 - v["back"]))


def bench(front, back, gap):
    """Run a brass zip between slash welts. Buttoned adjusters sit over the rear band."""
    collar(front, gap, span=133, length=53, role=FACING)
    slider(front, gap, 350)
    welt(front, (83, 133), (146, 117), zippered=True)
    for side in (-1, 1):
        welt(front, (side * 140, 234), (side * 79, 332), 19)
        piping(back, [(side * 139, 365), (side * 69, 371)], 23, BAND, 2.2)
        snap(back, side * 79, 370, 6, 4)
    square(back, 0, 112)


def rail_yoke(piece, cut):
    """Draw a low chevron across the shoulder blades with a stepped tail at each side."""
    v = piece.values
    fold_line(piece, v["y"] + 0.39 * abs(v["x"]) - 136 + 63 * (1 - v["back"]), 4, 4)
    piece.seam(v["wrist"] - cut.cuff - 8, 3, BAND)
    hemline(piece, 22 * v["back"] - 28 * fade(135, 170, abs(v["x"])))


def signal(front, back, gap):
    """Keep the pocket watch on the short side of a sloping timetable pocket."""
    buttons(front, gap, np.linspace(81, 446, 5), 7.6, offset=13)
    pocket(front, -111, 142, 71, 112, 28)
    pocket(front, 117, 153, 57, 57)
    flap(front, 117, 149, 59, 18, 11)
    for side in (-1, 1):
        welt(front, (side * 139, 281), (side * 80, 391), 24)
        piping(back, [(side * 114, 132), (side * 93, 303), (side * 112, 452)], 3, STITCH)
    square(back, 0, 185)


def summer(piece, cut):
    """Set a vented shoulder blade across the back and bell both short sleeves."""
    v = piece.values
    zip_track(piece)
    fold_line(piece, v["y"] - 103 + 0.16 * abs(v["x"]) + 126 * v["arm"], 4, 5)
    piece.seam(v["wrist"] - cut.cuff - 7, 5, FACING)
    gather(piece, cut, 5, 0)
    flare = fade(105, 0, v["wrist"]) * fade(0.23, 0.89, v["arm"])
    reshape(piece, 0.009 * flare[:, None] * v["clothNormal"])


def awning(front, back, gap):
    """Match two buttoned flaps to a pair of shallow open pockets."""
    collar(front, gap, span=138, length=75)
    slider(front, gap, 364)
    for side in (-1, 1):
        pocket(front, side * 110, 142, 64, 82)
        flap(front, side * 110, 137, 67, 23, 5)
        welt(front, (side * 79, 324), (side * 136, 303), 10)
    square(back, -98, 154)
