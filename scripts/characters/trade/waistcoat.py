"""A collarless pointed waistcoat with a pocket-watch chain and rear adjuster."""

import numpy as np

from coats.baltic_parts.panels import hemline, reshape
from coats.cuts import Cut
from coats.open_front import layer
from complexion import fade
from needlework import FACING, piping
from tops.night_folds import chain
from underwear.panels import BAND, BUTTON, STITCH

from .trim import snap


PROFILE = (76, 80, 52, 43, 74)
BUTTONS = (183, 226, 269, 312, 355)


def points(piece, cut):
    """Lower two front points from the pocket seams and notch the centre of the back."""
    v = piece.values
    x = abs(v["outer"][:, 0]) * 1000
    point = 51 * np.exp(-((x - 96) / 42)**2) - 9
    hemline(piece, point * (1 - v["back"]) - np.maximum(0, 22 - x) * v["back"])
    hip = fade(138, 0, v["hem"]) * fade(47, 108, x)
    reshape(piece, (0.012 * hip)[:, None] * v["clothNormal"])
    piece.cut(v["gap"] - 12, FACING, BAND)
    piece.seam(v["wrist"] - cut.cuff - 4, 1.8)
    piece.seam(v["hem"] - cut.hem - 3, 1.7)


def finish(front, back):
    """Set one row of horn buttons opposite narrow buttonholes and hang a short watch chain."""
    for down in BUTTONS:
        edge = np.interp(down, [0, 100, 220, 340, 500], PROFILE)
        snap(front, edge + 11, down, 5.9, 2.9)
        piping(front, [(-edge - 7, down), (-edge - 19, down)], 2.7, STITCH, 2)
    for side in (-1, 1):
        a, b = (side * 72, 299), (side * 132, 285)
        piping(front, [a, b], 12, BAND, 2.4)
        piping(front, [a, b], 2.1, FACING, 3.8)
        piping(back, [(side * 103, 53), (side * 69, 285), (side * 96, 378)], 1.8)
    piping(front, [(-95, 155), (-138, 146)], 9, BAND, 2.5)
    t = np.linspace(0, 1, 10)
    path = np.column_stack((58 + 63 * t, 269 + 19 * t + 38 * np.sin(t * np.pi)))
    chain(front.surface, front.xy(path))
    piping(back, [(-115, 287), (0, 304), (115, 287)], 19, FACING, 2.8)
    for side in (-1, 1):
        piping(back, [(side * 16, 291), (side * 16, 314)], 3.2, BUTTON, 4)
        y = 302.5 + side * 11.5
        piping(back, [(-16, y), (16, y)], 3.2, BUTTON, 4.2)
    piping(back, [(-4, 291), (-4, 314)], 3, BUTTON, 4.5)


def bake(block):
    """Leave the sleeve of the underlying blouse free from the shoulder to the cuff."""
    cut = Cut("watchmaker", "", 1.86, 33, 22, 7, -58, 2, 6)
    layer(block, 113, cut, PROFILE, finish=finish, paneling=points, fit="fitted",
          armhole=(157, 183), thickness=2)
