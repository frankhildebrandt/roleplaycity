"""Kreidehaus. Day suiting, linen, dinner dress, a cutaway tailcoat and a long Achkan."""

import numpy as np

from coats.atelier_parts.folds import turnups
from coats.baltic_parts.panels import hemline, reshape
from coats.rider_parts.panels import hem
from complexion import fade
from needlework import FACING, applique, piping, pocket
from trade.trim import snap
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .marks import chalk
from .trim import buttons, flap, lapel, welt


def waist(piece, take):
    """Press each side seam towards the natural waist, keeping the shirt placket untouched."""
    v = piece.values
    x = v["outer"][:, 0]
    level = np.exp(-((v["y"] - 274) / 95)**2)
    amount = level * fade(0.078, 0.156, abs(x)) * fade(0.34, 0.03, v["arm"])
    reshape(piece, (take * amount * np.sign(x))[:, None] * [-0.001, 0, 0])


def breast(front, y, square=False):
    """Roll the breast welt into a shallow curve and tuck two silk points behind it."""
    if square:
        for x, rise in ((-151, 18), (-138, 23)):
            top = [(x, y + 1), (x + 9, y - rise), (x + 18, y + 2)]
            bottom = [(u, y + 4) for u, _ in top]
            applique(front, top, bottom, BUTTON, 2.2, 3)
    line = [(-155, y), (-131, y + 4), (-109, y + 5)]
    piping(front, line, 12, BAND, 3.2)
    piping(front, np.subtract(line, [0, 5]), 2, STITCH, 4.4)


def darts(piece, cut):
    """Round the quarters of the slim coat beneath the lower of two buttons."""
    v = piece.values
    waist(piece, 4)
    piece.seam(v["wrist"] - 21, 2)
    front = fade(-0.04, -0.14, v["outer"][:, 2])
    hemline(piece, -54 * front * fade(74, 0, v["gap"]) - 32 * v["back"] * fade(36, 0, abs(v["x"])))


def balance(front, back, gap):
    """Frame the two-button break with a fine notch and short darts ending in the flaps."""
    profile = [(-61, 104), (-31, 124), (6, 131), (25, 105), (40, 134),
               (79, 118), (132, 94), (194, 75), (263, 54)]
    for s in (-1, 1):
        lapel(front, s, gap, profile, CLOTH)
        piping(front, [(s * 109, 196), (s * 92, 287), (s * 100, 349)], 1.9, STITCH)
        flap(front, s * 111, 346, 81, 28, 3, CLOTH)
        piping(back, [(s * 85, 100), (s * 63, 281), (s * 79, 470)], 2.2, STITCH)
    buttons(front, gap, (275, 351), 8, FACING, 12)
    breast(front, 152)
    chalk(back, 0, 63)


def double_vent(piece, cut):
    """Release both rear side bodies, keeping the double-breasted quarters straight."""
    v = piece.values
    hem(piece, cut, 82 * v["back"] * fade(38, 0, abs(abs(v["x"]) - 93)))
    waist(piece, 2)
    piece.seam(v["wrist"] - 33, 3, FACING)


def senate(front, back, gap):
    """Cut broad peaked lapels to the upper pair of a six-button front."""
    profile = [(-62, 103), (-27, 127), (-9, 108), (0, 156),
               (46, 138), (100, 109), (147, 85), (203, 54)]
    for s in (-1, 1):
        lapel(front, s, gap, profile, FACING)
        for x, y in ((110, 213), (94, 280), (92, 347)):
            snap(front, s * x, y, 8.6, 2.4, BUTTON)
        welt(front, (s * 76, 401), (s * 157, 393), 15)
        piping(back, [(s * 124, 54), (s * 83, 242), (s * 109, 454)], 2.5, STITCH)
    breast(front, 152, True)
    chalk(back, 0, 87)


def linen(piece, cut):
    """Lift the open corners higher than the unstructured back and turn up both sleeves."""
    v = piece.values
    piece.seam(v["hem"] - cut.hem - 6, 2.4)
    hemline(piece, 17 * v["back"] - 65 * (1 - v["back"]) * fade(69, 0, v["gap"]))


def pergola(front, back, gap):
    """Set three mitred patch pockets under a shallow, rounded notch."""
    turnups(front, 48, 7)
    profile = [(-61, 104), (-25, 124), (-4, 128), (12, 111), (23, 129),
               (39, 133), (88, 110), (149, 79), (195, 59)]
    for s in (-1, 1):
        lapel(front, s, gap, profile, CLOTH)
        pocket(front, s * 111, 318, 81, 114, -s * 6)
    pocket(front, -115, 150, 65, 76, 8)
    buttons(front, gap, np.linspace(207, 372, 3), 7.5, offset=13)
    chalk(back, 0, 66)


def dinner(piece, cut):
    """Suppress the waist below a long roll and cut the quarters back in a continuous curve."""
    v = piece.values
    waist(piece, 5)
    piece.seam(v["wrist"] - cut.cuff - 4, 3, FACING)
    hemline(piece, -42 * (1 - v["back"]) * fade(91, 0, v["gap"]))


def midnight(front, back, gap):
    """Sweep a single shawl facing down to one covered button and two narrow jetted pockets."""
    profile = [(-65, 107), (-45, 123), (-19, 133), (18, 138), (56, 136),
               (107, 125), (169, 105), (223, 81), (264, 65), (300, 54)]
    for s in (-1, 1):
        lapel(front, s, gap, profile, FACING)
        piping(front, [(s * 77, 369), (s * 150, 360)], 12, FACING, 2.4)
    buttons(front, gap, (319,), 9, FACING, 13)
    breast(front, 175, True)
    chalk(back, 0, 74)


def swallowtail(piece, cut):
    """Cut away both foreparts at the waist, leaving two narrow divided tails at the back."""
    v = piece.values
    x, _, z = v["outer"].T
    fork = 201 * fade(0.057, 0, abs(x)) * fade(0, 0.085, z)
    quarters = (320 + 32 * fade(0.095, 0.158, abs(x))) * fade(0.119, -0.035, z)
    hem(piece, cut, fork + quarters)
    waist(piece, 4)


def loggia(front, back, gap):
    """Leave the six waist buttons decorative and start the rear darts at two waist studs."""
    profile = [(-62, 100), (-31, 134), (-5, 116), (6, 154), (62, 141),
               (137, 119), (199, 101), (277, 68)]
    for s in (-1, 1):
        lapel(front, s, gap, profile, FACING)
        for x, y in ((124, 224), (107, 286), (87, 348)):
            snap(front, s * x, y, 8.3, 2.5, BAND)
        piping(back, [(s * 99, 101), (s * 61, 335), (s * 84, 622)], 3, BAND, 2.2)
        snap(back, s * 61, 335, 9, 3.2, FACING)
    breast(front, 173, True)
    chalk(back, 0, 66)


def side_vents(piece, cut):
    """Split the long skirt over each side seam and couch two fine lines at the cuffs."""
    v = piece.values
    hem(piece, cut, 97 * fade(0.061, 0, abs(v["outer"][:, 2] + 0.022)))
    waist(piece, 3)
    piece.seam(v["wrist"] - 37, 4, BUTTON)
    piece.seam(v["gap"] - 22, 2.6, BUTTON)


def gala(front, back, gap):
    """Pair a row of dress buttons with a silk square and two low pocket welts."""
    buttons(front, gap, np.linspace(45, 510, 8), 6.5, offset=16)
    breast(front, 149, True)
    for s in (-1, 1):
        welt(front, (s * 81, 379), (s * 151, 372), 16)
        piping(back, [(s * 103, 99), (s * 76, 286), (s * 104, 499)], 2.7, STITCH)
    chalk(back, 0, 63)
