"""Sailor collars, gathered sleeves and broad bowling stripes."""

from hansekontor import bar, stage
from hansekontor.collars import leaf
from hansekontor.details import placket, pocket
from hansekontor.pattern import Shirt
from needlework import FACING
from tops.cuts import Cut
from tops.details import sailor
from tops.facings import knot
from underwear.panels import BAND, STITCH

from .tailor import flank, flare, sash, yoke
from .trim import darts, fasten, flower, folds, lattice


def shore(front, back):
    sailor(front.surface, front.shoulder)
    back.tape([(-93, 62), (-93, 152), (93, 152), (93, 62)], 18, BAND, 4)


def milk(front, back):
    leaf(front, back, 5, 86, 44, rise=17, round_tip=24)
    placket(front, 72, 319, 6, role=BAND)
    darts(front, 103, 59, 87)


def tea(front, back):
    flower(front, 0, 141, 23)
    for x in (-1, 1):
        front.tape([(x * 88, 97), (x * 71, 222), (x * 41, 322)], 11, BAND, 3)
    fasten(back, 0, 102, 316, 6)


def poppy(front, back):
    folds(front, (-106, 92), (106, 92), 31, 16, 2)
    flower(front, 86, 105, 26)
    lattice(back, 0, 25, 197, 308, 4)


def meadow(front, back):
    lattice(front, 0, 43, 123, 289, 5)
    darts(front, 96, 71, 106, width=12, role=FACING)
    fasten(back, 0, 95, 348, 7, 6)


def cherry(front, back):
    leaf(front, back, 29, 86, 71, rise=19)
    placket(front, 107, 280, 3)
    for side in (-1, 1):
        front.tape([(side * 112, 274), (0, 309), (side * 56, 361 + side * 16)], 21, BAND, 5)
    knot(front.surface, front.xy([0, 309]), 1.9, .009)


def alley(front, back):
    leaf(front, back, 23, 73, 99, rise=17)
    placket(front, 96, 394, 5)
    for x in (-71, 71):
        front.tape([(x, 82), (x, 395)], 32, FACING, 3)
        front.tape([(x, 85), (x, 393)], 6, STITCH, 5)
    pocket(front, -71, 143, 67, 68)


def ranch(front, back):
    leaf(front, back, 18, 106, 82)
    placket(front, 81, 420, 7)
    for x in (-80, 80):
        pocket(front, x, 136, 88, 77, flap=23)
    back.tape([(-119, 89), (0, 164), (119, 89)], 12, BAND, 3)


def radio(front, back):
    leaf(front, back, 37, 113, 113, rise=20, role=BAND)
    placket(front, 112, 397, 4, width=28)
    pocket(front, -86, 128, 76, 78, slope=-13)
    darts(back, 89, 53, 92)


def tavern(front, back):
    bar.tabs(front)
    placket(front, 56, 391, 6, width=28)
    for y in (124, 180, 236):
        front.tape([(-39, y), (39, y)], 15, BAND, 5)
        front.stud(35, y, 7, 7)
    pocket(front, -81, 263, 65, 87)


SHIRTS = {
    193: Shirt(Cut("sailor", 436, 46, 23, 103, 0, .73, 13, 9, 25), 27, 16, shore, sash(345, 0, 39)),
    194: Shirt(Cut("blouse", 431, 39, 21, 94, 0, .61, 13, 13, 18), 29, 7, milk, flare(12, 27, 12)),
    195: Shirt(Cut("heart", 430, 67, 51, 117, 0, .47, 9, 15, 12), 17, 6, tea, sash(314, .08, 32)),
    196: Shirt(Cut("carmen", 444, 58, 64, 0, 0, 1.21, 15, 24, 27), 32, 13, poppy, flare(13, 31, 8), 13),
    197: Shirt(Cut("bodice", 417, 78, 57, 105, 150, 0, 6, 14, 21), 13, 5, meadow, flank(127, 85, 117, FACING)),
    198: Shirt(Cut("shirt", 432, 101, -8, 84, 0, .53, 12, 9, 21), 23, 12, cherry, sash(293, .09, 22)),
    199: Shirt(Cut("lapel", 453, 89, -12, 83, 0, .87, 16, 7, 15), 29, 16, alley, yoke(77, .12, BAND)),
    200: Shirt(Cut("shirt", 469, 74, -7, 78, 0, 1.85, 13, 6, 9), 62, 11, ranch, yoke(120, .37, FACING), 9),
    201: Shirt(Cut("lapel", 461, 104, -9, 88, 0, 1.63, 13, 8, 13), 51, 14, radio, stage.points, 7),
    202: Shirt(Cut("henley", 454, 48, 14, 89, 0, 1.28, 12, 14, 18), 39, 13, tavern, bar.rolled),
}
