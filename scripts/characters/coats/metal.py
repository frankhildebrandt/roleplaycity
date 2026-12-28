"""Studded, laced and distressed metal vests with original embroidered back panels."""

import numpy as np

from underwear.panels import BAND, BUTTON, STITCH

from .badges import Badge
from .facings import fold, lacing, points


def studs(panel, start, end, count, size=6):
    for x, y in np.linspace(start, end, count):
        panel.stud(x, y, size, 14)


def riff(front, back):
    """Run a fretted neck from a sharp guitar body up to six tuning pegs."""
    mark = Badge(back, 0, 174)
    mark.fill([(-49, -74, -70), (-18, -64, -32), (3, -56, 1),
               (41, -80, 46), (61, -94, -37), (96, -109, -78)], BAND, 10)
    mark.fill([(-12, -9, -4), (28, -21, 21), (69, -25, 52),
               (79, 10, 61), (88, 52, 73)], BAND, 11)
    mark.stripe([(-62, 54), (77, -88)], 17, BUTTON, 15)
    mark.stripe([(65, -77), (102, -107)], 21, STITCH, 17)
    for d in range(10, 68, 13):
        mark.stripe([(d - 6, -d - 14), (d + 6, -d - 2)], 4, BAND, 18)
    for k in range(3):
        mark.dot(62 + 10 * k, -91 - 8 * k, 5, 20)
        mark.dot(81 + 10 * k, -73 - 8 * k, 5, 20)
    for side in (-1, 1):
        points(front, side)
        studs(front, (side * 97, 91), (side * 146, 114), 4)
        front.pocket(side * 120, 139, 62, 81, False)
        back.tape([(side * 139, 46), (side * 107, 257), (side * 53, 390)], 8, STITCH)


def glass(front, back):
    """Hang chain swags under a sand timer on a long, scalloped vest."""
    mark = Badge(back, 0, 166)
    for y in (-96, 96):
        mark.stripe([(-91, y), (91, y)], 16, BUTTON, 12)
    for side in (-1, 1):
        mark.stripe([(side * 85, -89), (side * 85, 89)], 12, BAND)
        mark.stripe([(side * 61, -87), (side * 52, -45), (side * 8, 0),
                     (side * 52, 45), (side * 61, 87)], 9, BUTTON, 13)
        front.tape([(side * 77, 47), (side * 116, 61), (side * 132, 31)], 11, BAND)
        studs(front, (side * 74, 113), (side * 66, 353), 6, 8)
        front.tape([(side * 91, 158), (side * 128, 200), (side * 89, 310)], 10, STITCH)
    mark.fill([(-49, -40, 40), (-31, -27, 27), (-8, -2, 2)], BAND, 17)
    mark.fill([(53, -2, 2), (78, -47, 47)], BAND, 17)
    mark.stripe([(0, 1), (0, 52)], 4, BUTTON, 19)
    for drop in (47, 87):
        x = np.linspace(-122, 122, 17)
        back.tape(np.column_stack((x, 322 + drop * (1 - (x / 122)**2))), 8, BUTTON, 12)


def ram(front, back):
    """Curl two horns behind an angular ram skull above the raw denim edge."""
    mark = Badge(back, 0, 144)
    mark.fill([(-70, -11, 11), (-50, -49, 49), (-13, -61, 61), (13, -48, 48),
               (39, -33, 33), (78, -27, 27), (91, -13, 13)], BUTTON, 14)
    for side in (-1, 1):
        mark.stripe([(side * 31, -39), (side * 72, -80), (side * 114, -61),
                     (side * 125, -5), (side * 97, 30), (side * 76, 11)], 23, BAND, 9)
        mark.stripe([(side * 45, -16), (side * 22, -1)], 17, STITCH, 20)
        mark.stripe([(side * 11, 51), (side * 14, 71)], 9, STITCH, 20)
        for y in (16, 43):
            studs(front, (side * 93, y), (side * 154, y - 16), 4)
        front.zip((side * 137, 111), (side * 104, 151))
        front.tape([(side * 97, 238), (side * 125, 216), (side * 156, 239)], 22, BAND)
        front.stud(side * 125, 220, 8, 13)


def storm(front, back):
    """Cross two drumsticks behind a lightning bolt and stud one lapel."""
    mark = Badge(back, 0, 161)
    for side in (-1, 1):
        mark.stripe([(-side * 104, 93), (side * 103, -90)], 11, BAND)
        mark.dot(side * 106, -93, 10, 12)
        edge = fold(front, side, [(-73, 91, 108), (-25, 84, 121), (28, 77, 137),
                                  (56, 73, 105), (67, 74, 138), (96, 74, 112), (143, 74, 79)])
        front.tape(edge, 5, STITCH, 12)
    mark.fill([(-126, 16, 63), (-86, -11, 35), (-57, -30, 16), (-23, -53, 1),
               (11, -78, -8)], BUTTON, 16)
    mark.fill([(-20, -23, 71), (11, -8, 44), (50, -23, 13), (87, -36, -19), (121, -53, -48)], BUTTON, 16)
    studs(front, (92, 0), (93, 102), 6)
    lacing(front, -1, 204, 4)
    front.zip((138, 187), (89, 324))


def raven(front, back):
    """Fold a raven's wing down from the shoulders over a split row of feather tips."""
    mark = Badge(back, 0, 164)
    mark.fill([(-111, -55, -47), (-94, -71, -15), (-70, -93, 13), (-45, -108, 27),
               (-18, -109, 48), (9, -82, 61), (40, -68, 42), (73, -55, 17), (119, -107, -66)])
    mark.fill([(-71, 41, 65), (-59, 27, 89), (-45, 17, 107), (-34, 18, 123)], BAND, 10)
    mark.fill([(-36, 16, 79), (2, 11, 69), (28, 6, 49)], BAND, 11)
    mark.dot(68, -55, 7, 17)
    for i in range(4):
        mark.stripe([(-64 + 20 * i, -59 + 13 * i), (-83 + 20 * i, -11 + 12 * i),
                     (-97 + 21 * i, 31 + 16 * i)], 8, BUTTON, 15)
    for side in (-1, 1):
        lacing(front, side, 227, 3)
        for i in range(3):
            y = 33 * i
            edge = fold(front, side, [(y, 87, 107), (y + 22, 86, 134),
                                      (y + 44, 99, 138), (y + 76, 130, 134)], BAND, 13 - i * 2)
            front.tape(edge, 4, BUTTON, 16 - i * 2)
