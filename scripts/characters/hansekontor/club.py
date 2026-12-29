"""Bruchlicht · cutaways, repairs and a shirt for the last ferry."""

import numpy as np

from complexion import fade
from needlework import FACING, applique, piping
from tops.cuts import Cut
from tops.night_folds import chain
from underwear.panels import BAND, BUTTON, STITCH
from underwear.shifts import DARN, INSERT, PIPING, WAFFLE

from .collars import leaf, upright
from .details import placket, prism, zip_pull
from .pattern import Shirt


def buckle(front, x, y):
    """Fold the free webbing end under the bar of a rectangular slider."""
    frame = [(-19, -12), (19, -12), (19, 12), (-19, 12), (-19, -12)]
    front.tape(np.add(frame, [x, y]), 4.5, BUTTON, 7)
    front.tape([(x - 18, y), (x + 18, y)], 4, BUTTON, 8)


def rigging(front, back):
    """Join the two parallel chest straps to a single diagonal across the back."""
    for side in (-1, 1):
        x = side * 97
        y = 172 + side * 42
        line = [(side * 117, -21), (x, y - 25), (x, y + 23), (side * 118, 389)]
        piping(front, line, 25, FACING, 4)
        buckle(front, x, y)
        for down in (-12, 379):
            front.stud(side * 117, down, 4.7, 5)
        front.tape([(x + side * 9, y + 3), (x + side * 16, y + 73)], 12, BAND, 8)
    back.tape([(-111, -3), (-50, 119), (60, 274), (118, 385)], 23, FACING, 5)
    prism(back, 63, 117, 1.26)


def tear(piece):
    """Cut an uneven lower edge and let rough peaks fall below the left flank."""
    v = piece.values
    x = v["x"]
    teeth = (1 - 2 * abs((x + 20) / 66 - np.round((x + 20) / 66)))**2
    tail = 0.125 * x + 24 * teeth
    v["outer"][:, 1] -= 0.001 * tail * fade(123, 6, v["hem"])
    piece.cut(np.maximum(74 + v["x"] - 0.12 * v["y"], -v["y"] - 189), DARN)


def darn(front, back):
    """Bind the lips of three slanted tears to a dark underlay and staple the deepest one."""
    for i, start in enumerate((106, 157, 208)):
        t = np.linspace(0, 1, 14)
        x = -77 + 16 * i + t * (197 - i * 36)
        y = start + 32 * t + 5 * np.sin(2 * np.pi * t)
        depth = 1.3 + (16 - 4 * i) * np.sin(np.pi * t)
        upper, lower = np.column_stack((x, y)), np.column_stack((x, y + depth))
        applique(front, upper, lower, FACING, 3.3, 3)
        front.tape(lower, 3, BAND, 5.3)
        if i == 0:
            for j in (3, 5, 6, 10):
                front.tape([upper[j] - [2, 4], lower[j] + [1, 5]], 4, BUTTON, 6)
    prism(back, 0, 183, 2.45)


def chain_mail(front, back):
    """Hang a linked chain from a slanted pocket zip to the edge of a sleeveless shirt."""
    leaf(front, back, 26, 102, 80, rise=19, role=FACING)
    placket(front, 113, 419, 5, role=BAND)
    zip_pull(front, [(-109, 123), (-56, 149)])
    t = np.linspace(0, 1, 13)
    curve = np.column_stack((-105 - 36 * t, 155 + 40 * t + 57 * np.sin(np.pi * t)))
    chain(front.surface, front.xy(curve))
    for x, y in (curve[0], curve[-1]):
        front.stud(x, y, 5.7, 5.7)
    for i in range(5):
        front.stud(118 - 12 * i, 126 + 12 * i, 5.5, 2.8)
    prism(back, 0, 103, 1.24)


def mesh(piece):
    """Inset dark, open-knit flanks and preserve the plain, printable centre front."""
    v = piece.values
    side = abs(v["x"])
    arc = np.interp(-v["y"], [-29, 94, 146, 269, 453], [169, 178, 132, 116, 158])
    piece.cut(arc - side, WAFFLE)
    piece.cut(np.maximum(-v["y"] - 60, 111 - abs(v["x"])), INSERT)


def basement(front, back):
    """Cross two sets of cords on the curved chest yoke between two narrow welts."""
    span = 139
    for side in (-1, 1):
        for i in range(-7, 8):
            a, b = max(-span, -54 - 25 * i), min(span, 54 - 25 * i)
            x = np.linspace(a, b, 1 + int(np.ceil((b - a) / 15)))
            path = np.column_stack((side * x, 146 + x + 25 * i - 0.003 * x**2))
            front.tape(path, 3.6, BAND, 3.6 + 0.6 * side)
        back.tape([(side * 137, 95), (side * 98, 191), (side * 117, 292)], 6, PIPING, 3)
    x = np.linspace(-span, span, 23)
    for y in (92, 200):
        front.tape(np.column_stack((x, y - 0.003 * x**2)), 7, FACING, 5.4)
    prism(back, 0, 133, 1.5)


def terry(front, back):
    """Roll a wide open collar into the V and pipe the short horizontal breast welt."""
    leaf(front, back, 42, 93, 88, rise=15, round_tip=10)
    front.tape([(53, 136), (126, 128)], 11, BAND, 3.6)
    front.tape([(53, 143), (126, 135)], 2, STITCH, 4)
    prism(back, 0, 93, 0.82)


def bias(piece):
    """Sweep one panel into the shoulder and lower the opposite hip by four centimetres."""
    v = piece.values
    shirt = fade(223, 177, abs(v["x"]))
    v["outer"][:, 1] += 0.000125 * v["x"] * shirt * fade(190, 0, v["hem"])
    line = 33 + v["x"] - 0.33 * v["y"]
    piece.cut(line + 0.29 * np.maximum(0, -v["y"] - 196), INSERT)


def fog(front, back):
    """Rake a neon welt away from the high collar and around the end of the oblique zip."""
    upright(front, 43, FACING)
    zip_pull(front, [(0, 8), (-39, 93), (-90, 202)])
    front.tape([(-84, 214), (-45, 217), (102, 121)], 6, PIPING, 3)
    prism(back, 0, 86, 0.79)


SHIRTS = {
    88: Shirt(Cut("crew", 451, 27, 21, 94, 0, 0.41, 13, 16, 11), 9, 18, rigging),
    89: Shirt(Cut("scoop", 450, 67, 55, 107, 151, 0, 12, 9, 5), 6, 18, darn, tear),
    90: Shirt(Cut("shirt", 463, 110, -9, 78, 159, 0, 11, 6, 7), 12, 10, chain_mail),
    95: Shirt(Cut("net", 437, 22, -9, 79, 0, 0.61, 8, 24, 13), 34, 8, basement, mesh),
    96: Shirt(Cut("polo", 459, 116, -6, 92, 0, 0.73, 11, 12, 10), 26, 11, terry, gather=6),
    97: Shirt(Cut("fog", 449, -19, -29, 76, 0, 1.68, 9, 0, 9), 34, 11, fog, bias),
}
