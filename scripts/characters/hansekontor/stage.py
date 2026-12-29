"""Bruchlicht · pleated linen, braid, wide disco points and pin-gathered satin."""

import numpy as np

from complexion import fade
from needlework import FACING, SEQUIN, piping
from tops.cuts import Cut
from tops.facings import ribbon
from underwear.panels import BAND, BUTTON, CLOTH

from .collars import leaf, upright
from .details import placket, prism
from .pattern import Shirt


def frill(front, back):
    """Gather two plissé strips into the high neck, widening each pleat towards its free edge."""
    upright(front, 39)
    placket(front, 12, 375, 6, width=19, role=BAND)
    t = np.linspace(0, 1, 49)
    for side in (-1, 1):
        tooth = np.sin(16 * np.pi * t)
        width = 29 + 29 * np.sin(np.pi * t) + 6 * tooth
        y = 16 + 194 * t
        inside = front.xy(np.column_stack((side * np.full_like(t, 11), y)))
        outside = front.xy(np.column_stack((side * width, y + 6 + 14 * t)))
        a = front.surface.pin(inside, 0.006 + 0.001 * tooth)
        b = front.surface.pin(outside, 0.016 + 0.009 * tooth)
        if side < 0:
            a, b = b, a
        ribbon(front.shell, b, a, 0.0012, CLOTH, ridge=0.003)
    back.tape([(-118, 56), (0, 101), (118, 56)], 5, BAND, 2.6)


def points(piece):
    """Lift the side seam between two pointed front tails and a plain back."""
    v = piece.values
    side = abs(v["x"])
    tails = 35 * np.maximum(0, 1 - abs(side - 68) / 70)
    drop = (1 - v["back"]) * tails - 14 * fade(102, 167, side)
    v["outer"][:, 1] -= 0.001 * drop * fade(152, 5, v["hem"])
    piece.cut(-v["y"] - 88 + 0.26 * side, FACING)


def fanfare(front, back):
    """Loop a decreasing series of braids around paired brass terminals."""
    upright(front, 48, FACING)
    front.tape([(0, 9), (0, 424)], 19, FACING, 2.4)
    for i, y in enumerate((91, 137, 183, 229)):
        span = 116 - 12 * i
        t = np.linspace(-1, 1, 19)
        line = np.column_stack((span * t, y + 14 * (1 - t**2)))
        front.tape(line, 9, BAND, 4)
        for side in (-1, 1):
            front.stud(span * side, y, 7.5, 5)
    prism(back, 0, 166, 1.86)


def sparkle(piece):
    """Scoop the sequin yoke between two long points over the back of each shoulder."""
    v = piece.values
    side = abs(v["x"])
    edge = 56 + 62 * np.exp(-((side - 113) / 49)**2) + 37 * v["back"]
    piece.cut(-v["y"] - edge + 0.43 * np.maximum(0, side - 153), SEQUIN)


def disco(front, back):
    """Sweep extra-long collar leaves across the shoulder inserts, leaving the throat open."""
    leaf(front, back, 60, 118, 110, rise=21)
    placket(front, 121, 380, 5, width=17, role=BAND)
    for side in (-1, 1):
        front.tape([(side * 58, 145), (side * 79, 156), (side * 120, 132)], 4, BUTTON, 3.2)
    prism(back, 0, 208, 1.18)


def drape(front, back):
    """Draw three folds towards one shoulder and secure the gathering with a round brooch."""
    t = np.linspace(0, 1, 25)
    for i in range(3):
        x = 119 - 252 * t
        y = 14 + i * 6 + (83 + 32 * i) * t + (53 + 13 * i) * np.sin(np.pi * t)
        a = front.xy(np.column_stack((x, y)))
        b = front.xy(np.column_stack((x, y + 5 + 21 * np.sin(np.pi * t))))
        lift = 0.003 + (0.014 + 0.003 * i) * fade(1, 0.62, t)
        high = front.surface.pin(a, 0.002)
        roll = front.surface.pin(0.28 * a + 0.72 * b, lift)
        hem = front.surface.pin(b, lift - 0.002)
        inside = front.surface.pin((a + b) / 2, -0.003)
        front.shell.facing([high, roll, hem], [CLOTH, BAND if i == 2 else CLOTH], inside, closed=False)
    front.stud(113, 24, 14, 21)
    piping(back, [(-108, 61), (-35, 91), (83, 163)], 8, BAND, 3.4)


SHIRTS = {
    91: Shirt(Cut("bell", 457, -14, -23, 73, 0, 1.79, 11, 0, 0), 19, 16, frill, gather=9, tucked=True),
    92: Shirt(Cut("braid", 430, -23, -32, 75, 0, 0.91, 13, 0, 7), 48, 14, fanfare, points, 7),
    93: Shirt(Cut("lapel", 455, 119, -15, 89, 0, 1.83, 12, 8, 0), 59, 15, disco, sparkle, 17, True),
    94: Shirt(Cut("stage", 443, 49, 39, 101, 0, 0.32, 14, 8, 9), 14, 16, drape),
}
