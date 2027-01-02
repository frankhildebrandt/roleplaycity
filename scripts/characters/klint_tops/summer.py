"""Light wraps, fringe and broad collars for the beach."""

from hansekontor.collars import leaf
from hansekontor.details import placket, pocket
from hansekontor.pattern import Shirt
from tops.cuts import Cut
from tops.details import wrap
from tops.hardware import sail
from underwear.panels import BAND, STITCH
from underwear.shifts import WAFFLE

from .tailor import flank, flare, raglan, sash, yoke
from .trim import fasten, flower, folds, lattice, ring


def apricot(front, back):
    wrap(front.surface, front.shoulder)
    fasten(back, 0, 98, 210, 4)


def shells(front, back):
    for x in (-1, 1):
        folds(front, (x * 108, 121), (x * 12, 171), 18, 19, 3)
    ring(front, 0, 177, 19)
    lattice(back, 0, 23, 164, 301, 5)


def leaf_top(front, back):
    folds(front, (-62, 103), (64, 81), 65, 26, 3)
    fasten(back, 0, 142, 288, 5)


def hibiscus(front, back):
    flower(front, -74, 107, 31)
    folds(front, (-91, 187), (89, 276), 44, 18, 2)
    back.tape([(-103, 161), (0, 224), (103, 161)], 17, BAND, 4)


def rays(front, back):
    """Suspend tapered double-layer tassels from a V-shaped yoke."""
    for x in range(-96, 97, 16):
        start = 164 - .57 * abs(x)
        end = start + 92 + abs(x) * .17
        front.tape([(x, start), (x * 1.07, end)], 9, BAND, 6)
        front.stud(x * 1.07, end, 4, 8)
    front.tape([(-96, 109), (0, 164), (96, 109)], 16, STITCH, 8)


def crochet(front, back):
    for x, y in ((-84, 105), (-50, 133), (-16, 149), (19, 141)):
        flower(front, x, y, 17)
    lattice(back, 0, 19, 132, 246, 5)


def gull(front, back):
    for x in (-1, 1):
        front.tape([(54 * x, 327), (103 * x, 308)], 11, BAND, 3)
        ring(front, 92 * x, 312, 10)
    folds(back, (-102, 94), (102, 94), 51, 15, 2)


def regatta(front, back):
    for x in (-1, 1):
        front.tape([(x * 111, 21), (x * 53, 91), (0, 154)], 25, BAND, 5)
    ring(front, 0, 151, 14)
    sail(front.surface, -.079, front.shoulder - .175)
    back.tape([(-102, 44), (-102, 148), (102, 148), (102, 44)], 12, STITCH, 3)


def palms(front, back):
    leaf(front, back, 27, 74, 102, rise=13)
    placket(front, 113, 405, 4, width=19)
    pocket(front, -81, 137, 79, 81, slope=9)
    back.tape([(0, 109), (0, 314)], 16, BAND, 3)


def beach(front, back):
    leaf(front, back, 26, 84, 87, round_tip=6)
    lattice(front, 0, 21, 107, 181, 3)
    pocket(front, 72, 258, 81, 94)


SHIRTS = {
    203: Shirt(Cut("wrap", 435, 72, 39, 93, 0, .48, 9, 17, 18), 14, 11, apricot, flare(9, 26, 14, 16)),
    204: Shirt(Cut("bandeau", 431, 66, 119, 0, 0, 0, 7, 17, 21), 9, 6, shells, flare(8, 24, 10)),
    205: Shirt(Cut("halter_high", 451, -39, 105, 61, 93, 0, 11, 17, 11), 9, 16, leaf_top, sash(286, .16, 21)),
    206: Shirt(Cut("halter_v", 464, 109, 118, 63, 90, 0, 12, 13, 14), 12, 14, hibiscus, flare(6, 21, 8, 14)),
    207: Shirt(Cut("fringe", 430, 62, 71, 98, 137, 0, 11, 12, 14), 13, 16, rays, yoke(156, .56, BAND)),
    208: Shirt(Cut("crochet", 447, 76, 72, 117, 153, 0, 14, 17, 28), 14, 9, crochet, flank(145, 95, 135, WAFFLE)),
    209: Shirt(Cut("candy", 431, 37, 26, 95, 0, .36, 12, 13, 12), 13, 11, gull, raglan(121, .57)),
    210: Shirt(Cut("sailor", 460, 82, 16, 106, 0, .61, 15, 14, 13), 34, 13, regatta, yoke(92, .42, BAND)),
    211: Shirt(Cut("lapel", 463, 105, -9, 86, 0, .67, 14, 8, 9), 21, 20, palms, yoke(81, .14, rise=-23)),
    212: Shirt(Cut("polo", 453, 91, -6, 81, 0, .52, 16, 8, 14), 26, 18, beach, flank(143, 111, 139, WAFFLE)),
}
