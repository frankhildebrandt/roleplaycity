"""Schottmaß · city services and workshop."""

import numpy as np

from needlework import FACING, applique
from tops.cuts import Cut
from underwear.panels import BAND, BUTTON, CLOTH, STITCH
from underwear.shifts import INSERT

from .collars import leaf, upright
from .details import gauge, placket, pocket, zip_pull
from .pattern import Shirt


def dispatcher(front, back):
    """Flap pockets with a pressed centre pleat and a pointed convertible collar."""
    leaf(front, back, -4, 59, 37, rise=23)
    placket(front, 57, 373, 6)
    for side in (-1, 1):
        x = side * 85
        pocket(front, x, 107, 78, 87, flap=12)
        front.tape([(x, 137), (x, 192)], 8, BAND, 4)
    back.tape([(-137, 63), (0, 76), (137, 63)], 3, STITCH, 2)


def yoke(piece):
    """Carry the raised shoulders across the whole back, ending above the radio loop."""
    v = piece.values
    piece.cut(-v["y"] - 58 + 0.18 * abs(v["x"]) - 25 * v["back"], INSERT)


def radio(front, back):
    """Conceal a long working zip behind a narrow, side-fastened fly."""
    upright(front, 36)
    zip_pull(front, [(0, 10), (0, 363)], 24)
    front.tape([(-7, 61), (-7, 365)], 13, BAND, 5)
    front.tape([(-118, 114), (-57, 114)], 15, BAND, 2.4)
    front.tape([(-118, 114), (-57, 114)], 4, FACING, 3.8)
    front.tape([(81, 92), (85, 125), (99, 125), (103, 92)], 7, BAND, 4)
    gauge(back, 0, 134, 0.78)


def medic(front, back):
    """Lap a square-ended scrub neck above the pen slot and two hand openings."""
    for side in (-1, 1):
        front.tape([(side * 141, 263), (side * 89, 324)], 16, FACING, 2.1)
        front.tape([(side * 143, 266), (side * 91, 327)], 6, BAND, 3.4)
    pocket(front, 86, 103, 74, 81, slope=-4)
    front.tape([(102, 101), (102, 184)], 2, STITCH, 4.2)
    back.tape([(-115, 265), (0, 281), (115, 265)], 3, BAND, 2.2)


def warning(piece):
    """Wrap the lower torso in a second fabric and return the tape around both sleeves."""
    v = piece.values
    piece.cut(296 + v["y"] + 0.09 * abs(v["x"]), FACING)
    v["tape"] = -v["y"] - 253 + 0.035 * abs(v["x"])
    piece.cut(np.maximum(v["tape"], abs(v["x"]) - 185), STITCH)
    piece.cut(v["tape"] + 28, CLOTH, STITCH)
    piece.cut(v["arm"] - 62, STITCH)


def street(front, back):
    """Open polo with a glasses loop and two broad visibility bands over the shoulders."""
    leaf(front, back, 13, 66, 75, rise=17, role=BAND)
    placket(front, 75, 171, 2, role=FACING)
    front.tape([(-12, 144), (13, 147)], 8, BAND, 5.4)
    for panel in (front, back):
        for side in (-1, 1):
            y = np.linspace(0, 233, 18)
            mid = np.column_stack((side * (96 + 22 * (1 - y / 233)**2), y))
            applique(panel, mid - [14, 0], mid + [14, 0], STITCH, 4, 4)


def racing(piece):
    """Cut the swept side panels from the yoke down to tapered hip points."""
    v = piece.values
    seam = np.interp(-v["y"], [-38, 40, 182, 306, 468], [93, 82, 139, 103, 152])
    piece.cut(seam - abs(v["x"]), INSERT)


def engine(front, back):
    """Two-tone pit shirt with hidden snaps and a horizontal tool welt."""
    leaf(front, back, 11, 51, 79, rise=20, role=BAND)
    placket(front, 64, 422, 0, width=28)
    front.tape([(-121, 119), (-62, 119)], 12, BAND, 2.8)
    front.tape([(-121, 119), (-62, 119)], 3.5, FACING, 4)
    gauge(front, 78, 126, 0.66)
    for side in (-1, 1):
        back.tape([(side * 114, 110), (side * 125, 185), (side * 98, 274)], 4, STITCH, 2)


def smith(front, back):
    """Offset a protective placket away from the sternum and close it with flat snaps."""
    upright(front, 26, FACING)
    path = [(0, 4), (-31, 32), (-44, 58), (-44, 436)]
    front.tape(path, 36, BAND, 4.7)
    for y in range(63, 437, 64):
        front.stud(-44, y, 6, 5.3)
    pocket(front, 82, 113, 83, 102, flap=6, role=FACING)
    for x in (74, 92):
        front.tape([(x, 140), (x, 214)], 2.5, STITCH, 4.1)
    back.tape([(-142, 49), (0, 95), (142, 49)], 10, BAND, 2.6)


def carpenter(front, back):
    """Leave a short toggle at the open throat and split the deep rule pocket in two."""
    leaf(front, back, 32, 83, 91, rise=12, role=BAND)
    front.tape([(-32, 99), (31, 100)], 9, FACING, 2.4)
    front.tape([(-18, 98), (14, 104)], 9, BUTTON, 4)
    pocket(front, -89, 218, 91, 155, slope=19)
    front.tape([(-111, 214), (-111, 366)], 3, BAND, 4.2)
    front.tape([(-122, 161), (-122, 209)], 11, BAND, 2.2)
    gauge(back, 0, 110)


def saddle(piece):
    """Cut a back saddle along the shoulder blades, returning it over the armholes."""
    v = piece.values
    piece.cut(-v["y"] - 38 - 0.31 * abs(v["x"]) - 66 * v["back"], FACING)


def muscle(front, back):
    """Bring both darts into a single rear gusset below the saddle."""
    for side in (-1, 1):
        back.tape([(side * 119, 87), (0, 191)], 8, BAND, 2.5)
    gauge(front, -74, 129, 0.63)


SHIRTS = {
    68: Shirt(Cut("shirt", 458, 54, -21, 74, 0, 0.63, 10, 5, 0), 22, 12, dispatcher, tucked=True),
    69: Shirt(Cut("radio", 439, -6, -23, 73, 0, 1.81, 12, 0, 0), 46, 10, radio, yoke, 7, True),
    70: Shirt(Cut("jersey", 457, 79, 5, 92, 0, 0.49, 11, 16, 8), 13, 14, medic),
    71: Shirt(Cut("polo", 453, 72, -11, 75, 0, 1.34, 9, 6, 0), 26, 10, street, warning, 5),
    72: Shirt(Cut("lapel", 449, 61, -14, 81, 0, 0.81, 14, 5, 8), 29, 17, engine, racing),
    73: Shirt(Cut("smith", 461, -9, -17, 77, 0, 1.85, 16, 0, 11), 55, 17, smith, gather=9),
    74: Shirt(Cut("vneck", 465, 92, -7, 91, 0, 1.22, 14, 9, 14), 36, 24, carpenter, gather=12),
    75: Shirt(Cut("muscle", 470, 40, 21, 88, 132, 0, 9, 12, 6), 13, 9, muscle, saddle),
}
