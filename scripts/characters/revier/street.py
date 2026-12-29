"""Loose boxing satin, a sleeveless spray vest and an asymmetric club jacket."""

import numpy as np

from coats.badges import Badge
from coats.baltic_parts.panels import hemline, lap, reshape
from coats.facings import fold
from coats.shift_parts.panels import zip_track
from complexion import fade
from needlework import FACING, embroidery, piping, pocket
from source import BONES
from tops.night_folds import chain
from trade.trim import snap
from underwear.panels import BAND, BUTTON, CLOTH, STITCH
from underwear.weights import blend


def satin(piece, cut):
    """Continue the shawl facing to the floor of each panel, with flared sleeves and skirt pleats."""
    v = piece.values
    lap(piece, cut)
    piece.cut(v["gap"] - 37, BAND)
    piece.seam(v["gap"] - 44, 4, BUTTON)
    piece.seam(v["hem"] - cut.hem - 8, 4, BUTTON)
    piece.seam(v["wrist"] - cut.cuff - 8, 5, BUTTON)
    arm = fade(0.16, 0.79, v["arm"])
    bell = 0.028 * arm * fade(179, 2, v["wrist"])
    bell += 0.010 * arm * fade(62, 18, v["wrist"])
    angle = np.arctan2(v["outer"][:, 0], -v["outer"][:, 2] - 0.028)
    pleat = (1 - arm) * fade(347, 33, v["hem"]) * np.cos(13 * angle + 0.002 * v["hem"])
    offset = (bell + 0.009 * pleat)[:, None] * v["clothNormal"]
    x, _, z = v["outer"].T
    front = fade(0, -0.15, z)
    swing = (1 - arm) * fade(374 - 58 * front, 55 - 93 * front, v["hem"])
    offset[:, 0] += swing * ((0.264 - 0.03 * front) * x + 0.045 * front**2 * np.sign(x))
    offset[:, 2] += swing * (0.003 + 0.011 * front**2 + 0.055 * fade(-0.036, 0.085, z))
    blend(v["weights"], BONES, 0.083 * swing * front, pelvis=1)
    reshape(piece, offset)
    hemline(piece, 24 * v["back"] - 29 * fade(89, 15, v["gap"]))


def rounds(front, back):
    """Thread a loose satin sash past the pockets and embroider a ring bell above three ropes."""
    for side in (-1, 1):
        edge = fold(front, side, [(-52, 94, 103), (-23, 86, 118), (18, 83, 133),
                                  (75, 82, 139), (121, 82, 131), (204, 79, 112)], BAND, 4)
        piping(front, edge, 4, BUTTON, 5.3)
        pocket(front, side * 147, 410, 69, 112, side * 13)
        piping(front, [(side * 112, 404), (side * 181, 417)], 11, BUTTON, 4.8)
        end = 559 + 42 * side
        sash = [(side * 141, 325), (side * 111, 338), (side * 101, 371), (side * 165, end)]
        piping(front, sash, 35, FACING, 7)
        piping(front, np.add(sash, [side * 11, 0]), 3, BUTTON, 8.5)
        piping(front, [(side * 123, 302), (side * 128, 361)], 12, CLOTH, 10)
    piping(back, [(-152, 319), (0, 334), (152, 319)], 35, FACING, 3)
    for x in (-108, 108):
        piping(back, [(x, 293), (x, 354)], 13, CLOTH, 4.6)
    badge = Badge(back, 0, 129)
    embroidery(badge, [(-64, -8, 8), (-59, -12, 12), (-46, -12, 12),
                       (-38, -30, 30), (-22, -42, 42), (16, -48, 48),
                       (31, -62, 62), (38, -62, 62)], BUTTON, 2.2)
    piping(back, [(-45, 154), (45, 154)], 6, CLOTH, 3.7)
    snap(back, 0, 176, 12, 2.6, BUTTON)
    for i in range(3):
        x = 119 - i * 18
        piping(back, [(-x, 201 + i * 15), (x, 201 + i * 15)], 5, BUTTON, 2)


def canvas(piece, cut):
    """Cut a reinforced V-neck with a dipped back and deep canvas armhole returns."""
    v = piece.values
    lap(piece, cut)
    zip_track(piece)
    v["bib"] = v["y"] + 0.19 * abs(v["x"]) - 96 - 22 * v["back"]
    piece.cut(v["bib"], FACING)
    piece.seam(v["bib"] - 8, 2.5)
    piece.seam(v["wrist"] - cut.cuff - 5, 2.5)
    piece.seam(v["hem"] - cut.hem - 6, 2)
    hemline(piece, 31 * v["back"] - 26 * fade(116, 35, abs(v["x"])) * (1 - v["back"]))


def nozzle(front, back):
    """Separate spare caps, thin markers and folded stencils into individual pockets."""
    for side in (-1, 1):
        pocket(front, side * 109, 287, 85, 128, -side * 16)
        piping(front, [(side * 109, 287), (side * 109, 416)], 3, BAND, 4)
    pocket(front, -107, 121, 63, 85)
    for x, y in ((-125, 102), (-107, 92), (-89, 107)):
        piping(front, [(x, y), (x, 120)], 11, BUTTON, 2.3)
        piping(front, [(x - 6, y), (x + 6, y)], 6, BAND, 4)
    for i in range(3):
        y = 144 + 32 * i
        piping(front, [(78, y), (138, y - 4)], 21, BAND, 2.1)
        for x in (94, 122):
            snap(front, x, y - 2, 9.5, 4.6, FACING, 4)
    badge = Badge(back, -39, 219)
    embroidery(badge, [(-47, -16, 16), (-28, -34, 34), (59, -34, 34), (63, -32, 32)], BAND, 2.1)
    piping(back, [(-39, 170), (-39, 148)], 23, STITCH, 2.3)
    for i in range(3):
        y = (i - 1) * 47
        piping(back, [(-10, 155), (62, 155 + y)], 6, BAND, 2.7)
        snap(back, 79, 155 + y, 7.3, 2.1, BAND, 1.1)


def bias(piece, cut):
    """Slide the two opening edges together along the bias and cut the hem on a second slant."""
    v = piece.values
    zip_track(piece)
    piece.seam(v["wrist"] - 43, 6, BUTTON)
    piece.seam(v["hem"] - cut.hem - 6, 3)
    piece.cut(np.maximum(v["x"] + 109 - 0.16 * v["y"], v["y"] - 131), FACING)
    span = np.interp(v["y"], [-47, 21, 43, 59, 132, 212], [23, 70, 38, 77, 42, 8])
    v["lapel"] = np.maximum.reduce((v["gap"] - span, 37 - v["x"], 105 * (v["back"] - 0.27)))
    piece.cut(v["lapel"], BAND)
    piece.seam(v["lapel"] - 4, 3.2, BUTTON)
    change = np.interp(v["y"], [0, 102, 210, 371], [2, 10, 2, -12])
    bias = change * fade(114, 9, v["gap"]) * (1 - v["back"])
    chest = np.exp(-((v["y"] - 121) / 98)**2) * fade(194, 139, abs(v["x"])) * (1 - v["back"])
    roll = fade(-51, -9, v["lapel"]) * fade(11, 0, v["lapel"])
    relief = 0.023 * chest + 0.007 * roll
    reshape(piece, bias[:, None] * [0.001, 0, 0] + relief[:, None] * [0, 0, -1])
    hemline(piece, 0.19 * v["x"] + 8 * np.cos(0.032 * v["x"]))


def polarity(front, back):
    """Set one tall lapel against a tab collar and hang a linked chain beside the diagonal zip."""
    fold(front, -1, [(-53, 89, 102), (-15, 78, 123), (21, 83, 124), (71, 109, 113)], FACING, 4)
    for x, y in ((113, 9), (133, 65), (119, 88), (111, 112), (-102, 32)):
        snap(front, x, y, 5.8, 6.9)
    piping(front, [(-140, 123), (-82, 154)], 15, BAND, 2.2)
    piping(front, [(-140, 123), (-82, 154)], 5, BUTTON, 3.6)
    t = np.linspace(0, 1, 18)
    line = np.column_stack((-79 - 61 * t, 157 - 12 * t + 88 * np.sin(np.pi * t)))
    chain(front.surface, front.xy(line))
    for x, y in (line[0], line[-1]):
        snap(front, x, y, 6, 5)
    piping(front, [(122, 224), (65, 305)], 6, BUTTON, 2.5)
    embroidery(Badge(back, 0, 145), [(-95, 16, 67), (-14, -58, 4), (6, -71, 68),
                                     (14, -8, 62), (109, -55, -52)], BAND, 2.2)
    for sign in (-1, 1):
        for i in range(3):
            x, y = 90 * sign, 107 + 31 * i
            piping(back, [(x, y), (x + sign * (42 - i * 10), y + 22)], 7, STITCH, 2.1)
