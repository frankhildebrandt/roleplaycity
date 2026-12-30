"""Light layers, buttoned shoulders and knits for the waterfront."""

from hansekontor import bar
from hansekontor.collars import leaf, upright
from hansekontor.details import placket, pocket, zip_pull
from hansekontor.pattern import Shirt
from tops.cuts import Cut
from tops.hardware import sail
from underwear.panels import BAND, STITCH
from underwear.shifts import WAFFLE

from .tailor import flank, flare, raglan, yoke
from .trim import darts, fasten, flower, lattice


def sea(front, back):
    upright(front, 31)
    lattice(front, 0, 29, 51, 160, 4)
    pocket(front, -78, 195, 86, 97, slope=-7)


def coffee(front, back):
    for x in (-1, 1):
        front.tape([(97 * x, 12), (91 * x, 53)], 15, BAND, 4)
        front.stud(91 * x, 49, 5, 6)
    pocket(back, -69, 299, 62, 65)


def meadow(front, back):
    flower(front, -95, 92, 20)
    darts(front, 106, 81, 102, start=138)
    fasten(back, 0, 67, 177, 4)


def moss(front, back):
    leaf(front, back, 23, 76, 80, rise=19)
    zip_pull(front, [(0, 91), (0, 191)])
    pocket(front, -85, 137, 77, 82)


def henley(front, back):
    placket(front, 55, 215, 5, width=31, role=BAND)
    darts(back, 88, 52, 86, start=146)


def dune(front, back):
    upright(front, 53, rolled=True)
    for x in (-1, 1):
        front.tape([(x * 65, 26), (x * 121, 51)], 21, BAND, 3)
        for offset in range(3):
            front.stud(x * (72 + 20 * offset), 30 + 9 * offset, 6, 5)


def polar(front, back):
    upright(front, 72, rolled=True)
    zip_pull(front, [(-52, 14), (-83, 91), (-83, 149)])
    front.welts(199, 98)


def ferry(front, back):
    for x in (-1, 1):
        front.tape([(x * 116, 35), (x * 77, 43)], 17, BAND, 3)
        front.stud(x * 91, 40, 6, 5)
    sail(back.surface, 0, back.shoulder - .137)


def cabin(front, back):
    leaf(front, back, 47, 105, 78)
    placket(front, 128, 409, 4, width=29)
    for x in (-79, 79):
        pocket(front, x, 126, 91, 81, flap=14)


def sunday(front, back):
    leaf(front, back, 11, 59, 67, round_tip=14)
    placket(front, 67, 429, 7, width=22)
    front.tape([(-120, 139), (-49, 131)], 11, STITCH, 4)
    back.tape([(-104, 69), (0, 93), (104, 69)], 9, BAND, 3)


SHIRTS = {
    163: Shirt(Cut("fisher", 463, -3, -17, 81, 0, 1.64, 15, 8, 24), 43, 16, sea, yoke(76, .25, WAFFLE), 5),
    164: Shirt(Cut("vneck", 453, 58, 12, 86, 0, .54, 11, 17, 13), 23, 13, coffee, raglan(116, .49)),
    165: Shirt(Cut("scoop", 442, 96, 40, 109, 0, .72, 10, 12, 9), 19, 8, meadow, flare(11, 18, 8)),
    166: Shirt(Cut("polo", 464, 83, -7, 77, 0, .83, 14, 8, 14), 26, 13, moss, flank(153, 114, 139, WAFFLE)),
    167: Shirt(Cut("henley", 445, 42, 17, 88, 0, 1.42, 10, 14, 28), 32, 7, henley, bar.rolled),
    168: Shirt(Cut("crew", 456, -11, -22, 78, 0, 1.84, 19, 9, 41), 53, 14, dune, yoke(98, .21, BAND), 15),
    169: Shirt(Cut("crew", 464, -18, -29, 75, 0, 1.74, 15, 0, 37), 49, 19, polar, raglan(92, .57, WAFFLE), 8),
    170: Shirt(Cut("boat", 448, 35, 29, 118, 0, 1.12, 11, 18, 18), 33, 12, ferry, yoke(58, .04, BAND)),
    171: Shirt(Cut("shirt", 468, 121, -5, 84, 0, 1.32, 16, 11, 15), 44, 18, cabin, bar.rolled),
    172: Shirt(Cut("shirt", 460, 62, -11, 75, 0, .67, 12, 7, 8), 18, 15, sunday, yoke(75, .12, rise=-18)),
}
