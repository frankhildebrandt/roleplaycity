"""Front closures, small badges and repairs below the Tidenbruch shoulder line."""

import numpy as np

from coats.badges import Badge
from needlework import SEQUIN, crow, darn, piping, pocket
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from . import collars, volume
from .night_folds import fold


def mechanic(front, back):
    """Slip a pencil behind the right pocket and hide the shirt buttons under a flat fly."""
    collars.collar(front.shell, front.shoulder, "polo")
    piping(front, [(0, 83), (0, 449)], 16, CLOTH, 2.5)
    piping(front, [(-7, 86), (-7, 449)], 2, STITCH, 3.5)
    for side in (-1, 1):
        pocket(front, side * 81, 106, 76, 80, 5 * side)
    piping(front, [(98, 107), (98, 183)], 2, STITCH, 4.2)
    piping(front, [(108, 108), (108, 80)], 5, BAND, 3.5)
    piping(front, [(108, 88), (108, 80)], 5, BUTTON, 4.6)
    front.stud(-81, 117, 3.5, 3)
    back.tape([(-8, 61), (0, 76), (8, 61)], 4, BAND, 3)


def pins(front, back):
    """Bridge a folded diagonal with three wire pins, each with a separate catch."""
    piping(front, [(-66, 122), (47, 284)], 16, BAND, 2.5)
    for x, y in ((-40, 160), (-10, 202), (20, 244)):
        points = np.array([(-21, 12), (-17, 16), (21, -11), (20, -14), (13, -16), (-21, 12)])
        piping(front, points + [x, y], 2.1, BUTTON, 4.5)
        front.stud(x + 18, y - 13, 3.4, 3)
    for i in range(4):
        back.tape([(-68 + i * 18, 162 - 6 * i), (-61 + i * 18, 176 - 6 * i)], 3, STITCH, 1.7)


def route(front, back):
    """Carry the diagonal into a welt opening and a fine half zip."""
    volume.collar(front.shell, "mandarin", front.shoulder)
    for path in ([(0, 0), (0, 158)], [(-93, 325), (61, 269)]):
        piping(front, path, 13, BAND, 2.8)
        piping(front, path, 2.5, BUTTON, 4)
        x, y = path[0]
        front.tape([(x, y), (x + 4, y + 16)], 5, BUTTON, 5)
    piping(back, [(-83, 354), (27, 316), (85, 317)], 4, BAND)


def pin_tuck(front, back):
    """Taper a pleated dress bib around a row of four small collar studs."""
    collars.collar(front.shell, front.shoulder, "shirt")
    piping(front, [(0, 119), (0, 461)], 12, BAND, 2.3)
    for y in range(141, 411, 84):
        front.stud(0, y, 3.8, 2.4)
    for side in (-1, 1):
        for offset in (16, 24, 32):
            piping(front, [(side * offset, 116), (side * offset, 219),
                           (side * (offset - 5), 309 - offset)], 2.4, STITCH, 1.7)
        piping(back, [(side * 92, 63), (side * 65, 288), (side * 79, 431)], 1.7)


def cascade(front):
    """Roll two shallow folds into the bias-cut sequin panel below the narrow straps."""
    t = np.linspace(-1, 1, 25)
    for i in range(2):
        edge = front.xy(np.column_stack(((82 - i * 4) * t, 106 + i * 7 + (38 + 11 * i) * (1 - t*t))))
        lip = edge.copy()
        lip[:, 1] -= 0.003 + 0.011 * (1 - t*t)
        fold(front.surface, edge, lip, 0.007 + 0.002 * i, SEQUIN)


def decorate(index, front, back):
    """Pin only to the base cloth so overlapping pieces keep their original body weights."""
    if index == 55:
        piping(front, [(-25, 29), (0, 52), (25, 29)], 3)
    elif index == 56:
        mechanic(front, back)
    elif index == 57:
        pins(front, back)
    elif index == 58:
        darn(front, -111, 240, 85, 91, -15)
        darn(front, 36, 117, 57, 48, 7, STITCH)
        darn(back, -40, 302, 99, 73, 16)
        for i in range(6):
            front.tape([(44 + 9 * i, 367 - i * 3), (49 + 9 * i, 381 - i * 3)], 2.4, BAND, 2)
    elif index == 59:
        route(front, back)
    elif index == 60:
        crow(Badge(back, 0, 164))
        crow(Badge(front, 84, 392, 0.21))
    elif index == 61:
        pin_tuck(front, back)
    elif index == 62:
        cascade(front)
