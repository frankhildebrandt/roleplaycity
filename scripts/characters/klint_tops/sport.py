"""Swept cooling panels, elastic hems, race pockets and training zips."""

from hansekontor import work
from hansekontor.collars import leaf, upright
from hansekontor.details import placket, pocket, zip_pull
from hansekontor.pattern import Shirt
from needlework import FACING
from tops.cuts import Cut
from underwear.panels import BAND, STITCH
from underwear.shifts import INSERT, PIPING, WAFFLE

from .tailor import flank, raglan, sash, yoke
from .trim import ring


def power(front, back):
    for side in (-1, 1):
        front.tape([(109 * side, 301), (48 * side, 367)], 13, BAND, 3)
        back.tape([(99 * side, 78), (0, 221)], 16, WAFFLE, 3)


def glacier(front, back):
    zip_pull(front, [(0, 51), (0, 190)], 12)
    for x in (-66, 0, 66):
        pocket(back, x, 238, 62, 106)


def home(front, back):
    for side in (-1, 1):
        for i in range(2):
            x = side * (104 + i * 19)
            front.tape([(x, 13), (x * .91, 64)], 9, PIPING, 3)
    back.tape([(-101, 55), (0, 91), (101, 55)], 17, BAND, 3)


def sprint(front, back):
    zip_pull(back, [(-78, 298), (78, 298)], 11)
    for i in range(3):
        back.tape([(-90 + i * 18, 120), (0, 188 - 15 * i), (90 - i * 18, 120)], 6, PIPING, 3)


def wind(front, back):
    upright(front, 56, FACING)
    zip_pull(front, [(0, 17), (0, 408)], 22)
    for x in (-1, 1):
        zip_pull(front, [(x * 114, 237), (x * 64, 337)], 11)


def north(front, back):
    for x in (-1, 1):
        back.tape([(x * 112, 52), (x * 71, 176), (x * 98, 350)], 19, BAND, 4)
    ring(back, 0, 83, 11)


def red(front, back):
    front.cords()
    front.tape([(-103, 176), (0, 264), (103, 176)], 36, FACING, 4)
    back.tape([(-91, 163), (91, 163)], 25, BAND, 4)


def surf(front, back):
    upright(front, 29)
    zip_pull(back, [(0, 7), (0, 314)], 16)
    back.tape([(0, 23), (38, 183)], 10, FACING, 7)


def pit(front, back):
    leaf(front, back, 24, 81, 69, role=FACING)
    placket(front, 87, 406, 6, width=23)
    pocket(front, 78, 114, 81, 79, slope=18)
    zip_pull(front, [(-115, 145), (-45, 122)], 12)


def climbing(front, back):
    for x in (-1, 1):
        front.tape([(x * 92, 111), (x * 30, 190), (x * 92, 275)], 14, INSERT, 3)
    pocket(back, 0, 248, 99, 87, flap=11)


SHIRTS = {
    173: Shirt(Cut("muscle", 466, 67, 30, 91, 139, 0, 11, 16, 18), 15, 13, power, flank(149, 103, 145, WAFFLE)),
    174: Shirt(Cut("racer", 449, 35, 13, 81, 159, 0, 6, 13, 23), 12, 5, glacier, sash(204, -.31, 24, PIPING)),
    175: Shirt(Cut("jersey", 451, 61, 8, 86, 0, .72, 13, 20, 19), 35, 15, home, work.racing),
    176: Shirt(Cut("run", 429, 22, 14, 90, 0, .39, 9, 8, 9), 11, 9, sprint, raglan(102, .65, WAFFLE)),
    177: Shirt(Cut("track", 459, -15, -29, 78, 0, 1.83, 18, 8, 39), 46, 22, wind, yoke(194, .45, INSERT), 15),
    178: Shirt(Cut("ringer", 445, 43, 25, 88, 0, .54, 10, 23, 9), 31, 13, north, raglan(112, .63, FACING)),
    179: Shirt(Cut("hood", 440, 16, 4, 87, 157, 0, 16, 20, 49), 23, 16, red, flank(141, 91, 141)),
    180: Shirt(Cut("speed", 465, -9, -23, 76, 0, 1.72, 6, 4, 22), 27, 4, surf, raglan(89, .41, INSERT)),
    181: Shirt(Cut("polo", 464, 75, -15, 81, 0, .79, 12, 9, 8), 33, 16, pit, yoke(89, .18, rise=-45)),
    182: Shirt(Cut("muscle", 458, 73, 52, 93, 147, 0, 9, 11, 17), 10, 7, climbing, sash(335, .18, 19)),
}
