"""Raised facings, pockets, fasteners and embroidery for the Klint outerwear."""

import numpy as np

from coats.facings import lacing
from needlework import FACING, piping, pocket
from nordsteg.formal import breast
from nordsteg.trim import buckle, buttons, collar, edge, flap, lapel, slider, welt
from trade.trim import gull, snap
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .cloth import BIAS


LAPELS = {
    "slim": [(-61, 102), (-25, 115), (3, 104), (19, 122), (80, 95), (161, 75), (219, 59)],
    "peak": [(-62, 107), (-36, 124), (-17, 107), (-6, 148), (55, 119), (133, 87), (181, 64)],
    "notch": [(-61, 106), (-19, 133), (7, 114), (23, 140), (84, 112), (143, 89), (180, 62)],
    "roll": [(-63, 107), (-28, 132), (15, 141), (66, 131), (125, 102), (192, 69)],
}


def trim(front, back, *, design):
    """Use the same stations for the projected hardware and for the runtime closure motion."""
    gap = design.gap
    features = design.decoration.split()
    if design.zip_end:
        down = design.zip_end - 33
        shift = np.interp(down, *np.array(BIAS).T) if design.outline == "bias" else 0
        slider(front, gap, down, shift=shift)
    if design.buttons and "double" not in features and "toggles" not in features:
        buttons(front, gap, design.buttons, 6.7, offset=13)
    for feature in features:
        if feature in ("breast", "square"):
            breast(front, 153, feature == "square")
        elif feature == "points":
            collar(front, gap, 130, 58)
        elif feature == "gull":
            gull(front, -115, 113, 0.31)
        elif feature == "rearbag":
            pocket(back, 0, 280, 190, 96)
            for x in (-34, 34):
                piping(back, [(x, 281), (x, 375)], 5, BAND, 4)
        elif feature == "angle":
            welt(front, (-91, 135), (-149, 98), 15, zippered=True)
        elif feature == "sailor":
            for y in (61, 77):
                piping(back, [(-109, 0), (-103, y), (103, y), (109, 0)], 8, BAND, 3)
        elif feature == "prism":
            piping(back, [(-73, 91), (73, 91), (0, 226), (-73, 91)], 12, BUTTON, 3)
            piping(back, [(-41, 113), (41, 113), (0, 187), (-41, 113)], 6, BAND, 4)
        elif feature == "wings":
            gull(back, 0, 174, 1.33)
        elif feature == "bolt":
            piping(back, [(45, 59), (-40, 139), (31, 139), (-49, 243)], 18, BUTTON, 3.2)
        elif feature == "tab":
            flap(front, -119, 111, 62, 28)
        else:
            for side in (-1, 1):
                mirror(front, back, design, feature, side)


def mirror(front, back, design, feature, s):
    """Mirror paired trimmings in shoulder space, keeping pocket edges clear of the placket."""
    if feature in LAPELS:
        profile = [(y, max(x, edge(design.gap, y) + 10)) for y, x in LAPELS[feature]]
        lapel(front, s, design.gap, profile, FACING if feature in ("peak", "roll") else CLOTH)
    elif feature == "jets":
        welt(front, (s * 75, 369), (s * 152, 357), 11)
    elif feature == "ticket":
        y = 282 if design.cut.drop < 0 else 351
        welt(front, (s * 79, y), (s * 138, y - 17), 14)
        if s == 1:
            welt(front, (95, y - 37), (138, y - 50), 10)
    elif feature == "double":
        for i, y in enumerate(design.buttons):
            snap(front, s * (108 - min(2, i) * 9), y, 8, 3)
    elif feature == "flaps":
        flap(front, s * 113, 371, 79, 24, 5, CLOTH)
    elif feature == "braid":
        for x in (8, 14):
            path = [(s * (g + x), y) for g, y in zip(design.gap, [0, 100, 220, 340, 440])]
            piping(front, path[:4 if design.cut.drop < 0 else 5], 3, BUTTON, 2.4)
    elif feature == "darts":
        piping(back, [(s * 102, 69), (s * 67, 270), (s * 79, 329)], 3, STITCH, 2)
        piping(front, [(s * 125, 154), (s * 95, 260), (s * 101, 305)], 2, STITCH)
    elif feature in ("belt", "halfbelt"):
        piping(back, [(0, 331), (s * 118, 320)], 31, BAND, 4)
        snap(back, s * 107, 321, 7, 5)
        if feature == "belt":
            piping(front, [(s * 61, 332), (s * 142, 319)], 28, BAND, 3)
            buckle(front, s * 86, 328, 22, 30)
    elif feature == "storm":
        flap(front, s * 116, 67, 72, 49, 21, CLOTH)
        welt(front, (s * 145, 367), (s * 82, 457), 20)
    elif feature == "slash":
        welt(front, (s * 133, 254), (s * 79, 356), 19)
    elif feature == "slit":
        welt(front, (s * 136, 261), (s * 87, 338), 10, zippered=True)
    elif feature == "patch":
        pocket(front, s * 113, 247, 69, 92, s * 5)
    elif feature in ("cargo", "snapped"):
        if feature == "cargo":
            pocket(front, s * 117, 104, 71, 94)
        flap(front, s * 117, 100, 72, 27, 16)
    elif feature == "waiststuds":
        for i in range(3):
            snap(front, s * (110 - 11 * i), 222 + 51 * i, 8)
        snap(back, s * 54, 314, 9)
        piping(back, [(s * 54, 314), (s * 93, 564)], 4, BAND)
    elif feature == "petals":
        for i in range(3):
            piping(back, [(s * 5, 168), (s * (21 + i * 19), 121 + i * 8),
                          (s * (26 + i * 36), 57 + i * 20)], 6, BUTTON, 2 + i)
    elif feature == "fan":
        for i in range(5):
            piping(front, [(s * 91, 169), (s * (84 + i * 14), 53 + i * i * 4)], 5, BUTTON, 2.4)
    elif feature == "lacing":
        lacing(front, s, 91, 5)
    elif feature == "studs":
        for i in range(7):
            snap(front, s * (110 - 4 * i), 38 + i * 24, 5)
    elif feature == "straps":
        for i in range(3):
            piping(front, [(s * 81, 119 + i * 86), (s * 138, 103 + i * 86)], 17, BAND, 3.5)
            buckle(front, s * 109, 113 + i * 86)
    elif feature == "cords":
        end = (s * 93, 126 + s * 17)
        piping(front, [(s * 86, 1), (s * 103, 55), end], 6, BAND, 4.2)
        snap(front, *end, 5, 5)
    elif feature == "kangaroo":
        pocket(front, s * 106, 288, 74, 115, -s * 22)
    elif feature == "tools":
        pocket(front, s * 110, 249, 79, 120)
        for i in range(1 if s == 1 else 3):
            x = s * (87 + 18 * i)
            piping(front, [(x, 251), (x, 365)], 3, STITCH, 4)
    elif feature == "toggles":
        for y in design.buttons:
            x = edge(design.gap, y) + 13
            piping(front, [(s * x, y), (s * 123, y - 9)], 17, BAND, 4.1)
            piping(front, [(s * x, y - 13), (s * x, y + 13)], 8, BUTTON, 5.8)
    else:
        raise ValueError(feature)
