"""Loose street layers, repaired knit edges and cutaway shoulder panels."""

from hansekontor import club
from hansekontor.collars import upright
from hansekontor.details import pocket, zip_pull
from hansekontor.pattern import Shirt
from needlework import FACING, darn
from tops.cuts import Cut
from tops.volume import collar
from underwear.panels import BAND, STITCH
from underwear.shifts import DARN

from .tailor import flank, raglan, sash, yoke
from .trim import lattice, links, ring


def graffiti(front, back):
    collar(front.shell, "hood", front.shoulder)
    front.cords()
    front.welts(243)
    zip_pull(front, [(0, 44), (0, 404)], 18)


def base(front, back):
    for x in (-1, 1):
        front.tape([(114 * x, 333), (39 * x, 365)], 13, BAND, 4)
    back.tape([(-113, 80), (0, 123), (113, 80)], 7, STITCH, 4)


def bleach(front, back):
    club.darn(front, back)
    links(front, (-92, 247), (61, 287), 53, 17)


def tour(front, back):
    lattice(back, 0, 42, 84, 302, 7)
    for x in (-1, 1):
        ring(front, x * 96, 68, 9)


def cat(front, back):
    for x in (-1, 1):
        for i in range(3):
            y = 324 + i * 19
            front.tape([(64 * x, y), (103 * x, y - 16)], 4, STITCH, 5)
            front.stud(64 * x, y, 4, 6)
    links(back, (-110, 75), (110, 203), 74, 21)


def scrap(front, back):
    darn(front, -95, 116, 77, 104, -14)
    darn(front, 31, 254, 76, 98, 21, STITCH)
    darn(back, -39, 139, 103, 70, 24)
    pocket(front, 78, 99, 67, 82, slope=-16)


def pixels(front, back):
    upright(front, 41)
    zip_pull(front, [(0, 26), (-40, 145), (-40, 407)], 25)
    pocket(front, 55, 187, 105, 117, flap=14)
    club.buckle(front, 58, 232)


def acid(front, back):
    lattice(front, 57, 22, 126, 337, 7)
    for level in (127, 163, 199):
        front.tape([(-101, level + 19), (11, level - 12)], 9, FACING, 4)
    darn(back, -94, 238, 70, 80, 13)


def curb(front, back):
    pocket(back, -74, 242, 84, 100, slope=18)
    front.tape([(-112, 349), (91, 383)], 21, BAND, 4)
    ring(front, -98, 351, 12)


def tape(front, back):
    upright(front, 38, rolled=True)
    for side in (-1, 1):
        pocket(front, side * 71, 302, 87, 80, slope=15 * side)
    zip_pull(back, [(0, 23), (0, 141)])


SHIRTS = {
    153: Shirt(Cut("hood", 459, 24, 12, 88, 167, 0, 21, 15, 41), 19, 20, graffiti, flank(142, 106, 149)),
    154: Shirt(Cut("baseball", 470, 21, 11, 86, 0, 1.21, 16, 15, 8), 33, 19, base, raglan(95, .63, FACING)),
    155: Shirt(Cut("scoop", 451, 61, 45, 109, 158, 0, 11, 8, 8), 9, 10, bleach, club.tear),
    156: Shirt(Cut("concert", 456, 30, 11, 94, 0, .81, 19, 18, 12), 16, 24, tour, yoke(69, .17, DARN)),
    157: Shirt(Cut("scoop", 427, 54, 33, 105, 0, .39, 13, 11, 15), 13, 11, cat, sash(329, -.27, 16)),
    158: Shirt(Cut("crew", 449, 21, -6, 91, 0, 1.78, 18, 22, 34), 52, 23, scrap, raglan(105, .52, DARN), 19),
    159: Shirt(Cut("track", 465, -9, -17, 81, 0, 1.29, 17, 9, 40), 46, 16, pixels, yoke(122, .37)),
    160: Shirt(Cut("crew", 438, 34, 18, 98, 0, 1.81, 20, 21, 14), 40, 18, acid, club.tear, 21),
    161: Shirt(Cut("run", 447, 28, 12, 86, 0, .92, 18, 14, 17), 33, 22, curb, flank(146, 115, 145, DARN)),
    162: Shirt(Cut("crew", 463, -13, -25, 80, 0, 1.86, 16, 11, 38), 61, 20, tape, raglan(94, .48), 20),
}
