"""Dinner shirts, boned bodices and softly hanging fronts."""

from hansekontor import bar, stage
from hansekontor.collars import leaf, upright
from hansekontor.details import placket
from hansekontor.pattern import Shirt
from needlework import FACING, SEQUIN
from tops.cuts import Cut
from underwear.panels import BAND, STITCH

from .tailor import flank, flare, sash, yoke
from .trim import darts, fasten, flower, folds, lattice, links, ring


def garden(front, back):
    lattice(front, 0, 32, 116, 324, 6)
    flower(front, -75, 96, 26)
    darts(back, 90, 51, 72, width=10)


def fan(front, back):
    for x in (-103, -65, -32, 0, 32, 65, 103):
        front.tape([(x, 89), (x * .44, 292), (x * .61, 387)], 7, BAND, 4)
    flower(front, 0, 291, 21)


def pearl(front, back):
    fasten(front, 0, 108, 370, 11, 4)
    folds(back, (-102, 91), (102, 91), 46, 17, 2)


def cascade(front, back):
    folds(front, (-106, 74), (106, 74), 63, 24, 4)
    links(back, (-79, 119), (79, 119), 38, 14)


def opera(front, back):
    leaf(front, back, 54, 104, 85, role=FACING)
    for side in (-1, 1):
        front.tape([(side * 94, 93), (0, 232)], 29, FACING, 5)
    placket(front, 239, 389, 3, role=BAND)


def pleats(front, back):
    upright(front, 22)
    placket(front, 19, 411, 7, width=17)
    for x in (24, 36, 48, 60):
        for side in (-1, 1):
            front.tape([(side * x, 44), (side * x, 276 - x)], 5, STITCH, 3)


def salon(front, back):
    upright(front, 31)
    bar.bow(front)
    placket(front, 49, 395, 5, width=14)
    darts(front, 77, 38, 46, start=53, width=6, role=BAND)


def ivy(front, back):
    stage.frill(front, back)
    fasten(back, 0, 118, 261, 5, 4)


def pond(front, back):
    folds(front, (-81, 116), (87, 267), 46, 17, 3)
    flower(front, 88, 269, 26)
    folds(back, (-100, 158), (99, 158), 29, 15, 2)


def stars(front, back):
    for span, drop in ((78, 26), (89, 79), (100, 142)):
        links(back, (-span, 122), (span, 122), drop, 15 + drop // 10)
    ring(front, 0, 92, 15)
    fasten(front, 0, 123, 173, 3, 4)


SHIRTS = {
    133: Shirt(Cut("laceup", 409, 66, 96, 0, 0, 0, 7, 18, 12), 8, 4, garden, flank(127, 94, 125, FACING)),
    134: Shirt(Cut("bodice", 425, 64, 34, 96, 146, 0, 8, 12, 16), 10, 5, fan, flare(14, 24, 11)),
    135: Shirt(Cut("lace", 435, 88, 52, 120, 0, 1.65, 11, 21, 12), 36, 11, pearl, yoke(117, .37, SEQUIN)),
    136: Shirt(Cut("scoop", 458, 79, 89, 106, 153, 0, 12, 8, 10), 7, 18, cascade),
    137: Shirt(Cut("lapel", 466, 115, 9, 83, 0, .29, 9, 13, 7), 23, 5, opera, stage.points),
    138: Shirt(Cut("crew", 452, 1, -22, 74, 0, 1.66, 9, 4, 7), 61, 9, pleats, bar.bib, 9),
    139: Shirt(Cut("wing", 461, -14, -30, 75, 0, 1.89, 12, 6, 9), 49, 11, salon, sash(341, 0, 68, FACING)),
    140: Shirt(Cut("bell", 427, -9, -19, 76, 0, 1.47, 13, 4, 12), 38, 9, ivy, flare(8, 34, 15, -16)),
    141: Shirt(Cut("halter_wrap", 452, 94, 110, 67, 104, 0, 9, 9, 19), 9, 12, pond, sash(285, -.22, 41)),
    142: Shirt(Cut("scoop", 439, 66, 98, 91, 145, 0, 7, 17, 9), 12, 8, stars, flank(151, 104, 136, SEQUIN)),
}
