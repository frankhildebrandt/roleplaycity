"""Sailing shell, alpine jacket and the fictional Kanal Null service blouson."""

import numpy as np

from coats.baltic_parts.panels import hemline, reshape
from coats.facings import fold
from coats.rider_parts.panels import stripes
from coats.shift_parts.panels import zip_track
from complexion import fade
from needlework import FACING, piping, pocket
from trade.trim import snap
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


GATE = (73, 62, 56, 49, 61)


def slit(front, a, b):
    """Sandwich the inset pocket zip between two lips and tip the short pull to one side."""
    piping(front, [a, b], 17, FACING, 2.2)
    piping(front, [a, b], 3.2, BUTTON, 3.6)
    tip = np.add(a, [6, 25])
    piping(front, [a, tip], 7, BAND, 5)
    snap(front, *tip, 3.4, 5)


def oilskin(piece, cut):
    """Round the rear skirt and gather waterproof sleeves into double wrist seals."""
    v = piece.values
    zip_track(piece)
    stripes(piece, (94, 39, STITCH), (127, 9, BAND))
    piece.cut(v["wrist"] - 26, FACING, BAND)
    piece.seam(v["wrist"] - 59, 9, STITCH)
    v["flap"] = v["y"] + 0.19 * abs(v["x"]) - 105 + 152 * v["arm"]
    piece.seam(v["flap"], 6)
    piece.seam(v["hem"] - cut.hem - 6, 3)
    puff = fade(0.10, 0.8, v["arm"]) * np.exp(-((v["wrist"] - 104) / 49)**2)
    flap = fade(-49, -10, v["flap"]) * fade(12, -5, v["flap"])
    reshape(piece, (0.008 * puff + 0.007 * flap)[:, None] * v["clothNormal"])
    hemline(piece, 28 * v["back"] - 6 * fade(144, 58, abs(v["x"])))


def offshore(front, back):
    """Carry the beacon bars round the chest, with angled pocket openings below."""
    for side in (-1, 1):
        for x in (94, 115):
            piping(front, [(side * x, 111), (side * (x + 9), 187)], 14, STITCH, 2.2)
        slit(front, (side * 123, 241), (side * 84, 359))
        stripe = [(side * 137, 118), (side * 85, 136), (side * 32, 140)]
        piping(back, stripe, 29, STITCH, 2)
        piping(back, np.add(stripe, [0, 27]), 8, BAND, 2)
    piping(back, [(-15, 65), (-10, 110), (10, 110), (15, 65)], 12, BAND, 3.6)


def shell(piece, cut):
    """Sweep both shoulder inserts over the elbows and scoop the hem clear of a climbing belt."""
    v = piece.values
    zip_track(piece)
    side = abs(v["x"])
    v["saddle"] = np.minimum(v["y"] - 112 + side * 0.24, 145 - side + 0.068 * v["y"] - 90 * v["arm"])
    piece.cut(v["saddle"], FACING)
    piece.cut(v["wrist"] - cut.cuff, FACING, BAND)
    v["stripe"] = v["along"] * v["arm"]
    piece.cut(v["stripe"] - 139, STITCH, FACING)
    piece.cut(v["stripe"] - 116, FACING, STITCH)
    piece.seam(v["saddle"] - 10, 5)
    piece.seam(v["hem"] - cut.hem - 5, 2)
    side = fade(97, 148, abs(v["x"]))
    hip = fade(0.32, 0.06, v["arm"]) * np.exp(-((v["hem"] - 65) / 41)**2)
    reshape(piece, ((0.004 + 0.003 * side) * hip)[:, None] * v["clothNormal"])
    hemline(piece, -14 * side + 4 * v["back"])


def ridge(front, back):
    """Place the two radio slits high, over the belt line, and sew a double summit at the back."""
    for side in (-1, 1):
        slit(front, (side * 105, 121), (side * 92, 250))
        piping(front, [(side * 74, 302), (side * 127, 269)], 9, BAND, 2)
    piping(back, [(-112, 233), (-38, 151), (37, 234)], 17, STITCH, 2.2)
    piping(back, [(-16, 224), (51, 175), (108, 232)], 11, BAND, 3.6)
    piping(back, [(-113, 258), (110, 258)], 4, BAND, 2)


def blouson(piece, cut):
    """Draw the flanks in above the rib, letting excess cloth fall over the waistband."""
    v = piece.values
    piece.cut(v["y"] - 62 - 0.097 * abs(v["x"]) + 195 * v["arm"], FACING)
    piece.seam(v["y"] - 76 - 0.097 * abs(v["x"]) + 195 * v["arm"], 3)
    piece.seam(v["wrist"] - cut.cuff - 6, 3)
    piece.cut(abs(v["hem"] - 20) - 2, STITCH, BAND)
    fullness = np.exp(-((v["hem"] - 83) / 52)**2) * fade(0.4, 0.1, v["arm"])
    fullness *= (1 + 0.36 * np.sin(0.074 * v["x"])) * fade(19, 61, v["gap"])
    reshape(piece, 0.011 * fullness[:, None] * v["clothNormal"])


def gate(panel, x, y, scale):
    """Frame an empty canal lock between sliding gates with a level mark across the sill."""
    centre = [x, y]
    angle = np.linspace(0, 2 * np.pi, 33)
    oval = np.column_stack((39 * np.cos(angle), 50 * np.sin(angle)))
    piping(panel, centre + scale * oval, 13 * scale, BAND, 2.6)
    for side in (-1, 1):
        line = np.array([(43, -43), (84, -43), (84, 41), (56, 41)])
        piping(panel, centre + scale * line * [side, 1], 10 * scale, STITCH, 2.3)
    piping(panel, centre + scale * np.array([(-85, 67), (85, 67)]), 7 * scale, STITCH, 2.4)


def channel(front, back):
    """Fold a low collar onto six snaps and pair a ticket pocket with the canal mark."""
    for side in (-1, 1):
        edge = fold(front, side, [(-57, 91, 101), (-23, 79, 120), (7, 78, 126),
                                  (31, 91, 121), (61, 110, 114)], CLOTH, 4)
        piping(front, edge, 2, STITCH, 5.6)
        slit(front, (side * 137, 269), (side * 84, 366))
    for down in np.linspace(65, 413, 6):
        x = np.interp(down, [0, 100, 220, 340, 500], GATE) + 10
        snap(front, x, down, 6.7, 2.4)
        piping(front, [(-x - 6, down), (-x + 4, down)], 2.5, STITCH, 2)
    pocket(front, 113, 126, 67, 79)
    piping(front, [(102, 127), (102, 204)], 2, BAND, 4.3)
    gate(front, -111, 158, 0.32)
    gate(back, 0, 170, 1)
