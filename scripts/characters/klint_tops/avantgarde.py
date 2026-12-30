"""Sculpted silhouettes, asymmetric closures and suspended metalwork."""

from hansekontor import club, stage
from hansekontor.collars import upright
from hansekontor.details import zip_pull
from hansekontor.pattern import Shirt
from needlework import FACING, SEQUIN
from tops.cuts import Cut
from tops.night_folds import cape
from underwear.panels import BAND, BUTTON
from underwear.shifts import PIPING

from .tailor import flank, flare, sash, yoke
from .trim import darts, fasten, folds, lattice, links, ring


def arches(front, back):
    for span in (47, 82, 112):
        front.tape([(-span, 314), (-span * .79, 154), (0, 115 - span * .45),
                    (span * .79, 154), (span, 314)], 9, FACING, 4)
    lattice(back, 0, 42, 87, 293, 7)


def moth(front, back):
    upright(front, 52, rolled=True)
    for x in (-1, 1):
        folds(front, (x * 102, 75), (x * 14, 195), 42, 19, 3)
    fasten(front, 0, 97, 285, 6)


def glitch(front, back):
    for i in range(4):
        front.tape([(-110 + 11 * i, 166 + 47 * i), (82, 127 + 39 * i)], 14 + i * 4, FACING, 5)
    zip_pull(back, [(-73, 123), (77, 352)])


def ice(front, back):
    for x in (-1, 1):
        front.tape([(x * 97, 137), (0, 216), (x * 68, 332)], 18, SEQUIN, 6)
    ring(front, 0, 216, 18)
    lattice(back, 0, 29, 152, 344, 6)


def eclipse(front, back):
    cape(front.surface, front.shoulder, 1)
    folds(back, (-106, 61), (106, 61), 101, 34, 4, FACING)


def ink(front, back):
    folds(front, (-96, 92), (98, 335), 13, 25, 4)
    for x, y in ((71, 313), (87, 338), (103, 363)):
        front.stud(x, y, 8, 10)
    darts(back, 103, 37, 98, width=11, role=BAND)


def alarm(front, back):
    upright(front, 57, FACING)
    for i in range(3):
        y = 113 + 84 * i
        front.tape([(-108, y - 51), (106, y + 34)], 28, FACING, 4)
        club.buckle(front, -38, y - 23)
    zip_pull(back, [(0, 28), (0, 390)])


def spider(front, back):
    for i in range(4):
        links(front, (-87, 87 + 48 * i), (97, 152 + 51 * i), 56, 20)
    links(back, (95, 86), (-101, 224), 65, 23)
    ring(back, -101, 224, 18)


def brass(front, back):
    upright(front, 43)
    for i in range(4):
        x = 106 - 15 * i
        y = 84 + 51 * i
        front.tape([(-x, y), (0, y + 47), (x, y)], 14, BAND, 4)
        for side in (-1, 1):
            front.stud(side * x, y, 8, 6)
    back.tape([(0, 40), (0, 378)], 8, BUTTON, 3)


def pleat(front, back):
    folds(front, (-107, 63), (106, 168), 91, 28, 4)
    ring(front, -104, 67, 19)
    folds(back, (-103, 177), (103, 82), 71, 21, 3)


SHIRTS = {
    213: Shirt(Cut("bodice", 421, 47, 38, 89, 138, 0, 7, 13, 23), 12, 4, arches, flare(12, 37, 20, 24)),
    214: Shirt(Cut("bell", 438, -13, -25, 74, 0, 1.86, 10, 4, 15), 52, 15, moth, yoke(113, .38, FACING)),
    215: Shirt(Cut("diagonal", 445, 56, 63, 91, 0, 1.69, 10, 24, 23), 43, 9, glitch, sash(353, -.17, 27)),
    216: Shirt(Cut("laceup", 408, 76, 94, 0, 0, 0, 8, 18, 28), 11, 6, ice, flank(124, 81, 127, SEQUIN)),
    217: Shirt(Cut("bell", 456, 13, 6, 85, 0, .88, 17, 21, 17), 31, 21, eclipse, flare(6, 42, 14)),
    218: Shirt(Cut("surplice", 450, 106, 24, 102, 0, 1.65, 13, 19, 8), 49, 18, ink, club.bias, 12),
    219: Shirt(Cut("crew", 451, -8, -24, 76, 0, .73, 15, 8, 26), 32, 13, alarm, flank(141, 91, 136, PIPING)),
    220: Shirt(Cut("vneck", 445, 84, 37, 83, 149, 0, 12, 12, 18), 18, 7, spider, sash(362, .14, 32, FACING)),
    221: Shirt(Cut("crew", 431, -19, -31, 72, 0, 1.71, 15, 8, 14), 56, 14, brass, stage.points, 14),
    222: Shirt(Cut("scoop", 449, 52, 41, 97, 0, .47, 16, 9, 12), 21, 17, pleat, flare(7, 34, 16, 36)),
}
