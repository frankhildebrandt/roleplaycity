"""KAITAKT running, college, baseball and cycling jackets."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from ..badges import Badge
from ..facings import fold


def letter(badge, direction=1):
    """Split the two tracks of the K at the upright. The front is viewed from the opposite side."""
    for path in ([(-54, -78), (-54, 78)], [(-43, 9), (57, -78)], [(-23, -5), (59, 78)]):
        run = [(x * direction, y) for x, y in path]
        badge.stripe(run, 43, BAND, 9)
        badge.stripe(run, 23, BUTTON, 15)


def track(front, back):
    """Let the piping follow the waist into the two zip pockets."""
    for side in (-1, 1):
        front.tape([(side * 148, 127), (side * 139, 165), (side * 126, 238),
                    (side * 127, 279)], 7, BAND)
        front.zip((side * 127, 279), (side * 82, 381))
        back.tape([(side * 147, 122), (side * 100, 206), (side * 81, 300),
                   (side * 104, 427)], 10, BAND)
    front.tape([(-81, 145), (-121, 145)], 16, BAND)
    front.tape([(-81, 134), (-102, 134)], 5, BUTTON, 10)
    back.tape([(-57, 78), (0, 98), (57, 78)], 14, BUTTON)


def college(front, back):
    """Pair a chenille letter with a large back monogram between two laurel sprays."""
    letter(Badge(front, -119, 128, 0.33), -1)
    letter(Badge(back, 0, 178))
    for side in (-1, 1):
        front.tape([(side * 145, 301), (side * 93, 387)], 25, BAND)
        front.tape([(side * 145, 301), (side * 93, 387)], 6, STITCH, 10)
        back.tape([(side * 16, 317), (side * 91, 281), (side * 124, 220),
                   (side * 129, 154)], 8, BAND)
        for x, y in ((70, 292), (101, 265), (119, 232), (128, 196)):
            fold(back, side, [(y - 31, x + 23, x + 26), (y - 14, x + 6, x + 28),
                              (y + 3, x - 2, x + 3)], BUTTON, 12)
    for x, y in ((89, 49), (89, 121), (81, 193), (75, 265), (66, 337), (70, 409), (74, 458)):
        front.stud(x, y, 8)


def sprint(front, back):
    """Catch the short front corners in paired tabs and echo their angle across the back."""
    for side in (-1, 1):
        front.tape([(side * 86, 25), (side * 132, 9)], 21, CLOTH, 9)
        front.stud(side * 92, 23, 7, 14)
        front.tape([(side * 99, 164), (side * 136, 139)], 19, BAND)
        front.stud(side * 105, 161, 6, 12)
        back.tape([(side * 128, 96), (side * 50, 163), (side * 17, 222)], 18, BAND)
    back.tape([(0, 135), (0, 191)], 13, BUTTON, 9)


def ball(front, back):
    """Embroider a pitched ball on the chest and a squared-off player number on the back."""
    emblem = Badge(front, -123, 123, 0.30)
    emblem.fill([(-91, -15, 15), (-67, -63, 63), (-34, -85, 85), (0, -93, 93),
                 (34, -85, 85), (67, -63, 63), (91, -15, 15)])
    for side in (-1, 1):
        emblem.stripe([(side * 61, -65), (side * 35, -31), (side * 28, 0),
                       (side * 35, 31), (side * 61, 65)], 11, STITCH, 13)
        front.tape([(side * 100, 245), (side * 148, 210)], 14, BAND)
    for x, y in ((94, 103), (82, 185), (72, 267), (62, 349), (65, 431)):
        front.stud(x, y, 7, 10)
    for path in ([(-114, 139), (-76, 105), (-61, 105), (-61, 314)],
                 [(-106, 312), (-17, 312)], [(6, 108), (82, 108), (109, 123), (43, 318)]):
        back.tape(path, 39, BAND, 9)
        back.tape(path, 21, BUTTON, 14)


def cycle(front, back):
    """Divide the drop-tail pocket with elastic bindings and zip the middle compartment."""
    for side in (-1, 1):
        front.tape([(side * 141, 174), (side * 95, 267), (side * 111, 390)], 10, STITCH)
    front.zip((-82, 177), (-90, 254))
    y = np.linspace(320, 443, 7)
    left = np.column_stack((-139 + 0.11 * (y - 320), y))
    back.patch(left, left * [-1, 1], CLOTH, 10, 13)
    for x in (-133, -44, 44, 133):
        back.tape([(x, 322), (x * 0.92, 443)], 9, BAND, 14)
    back.tape([(-139, 320), (139, 320)], 15, BAND, 15)
    back.tape([(-37, 321), (37, 321)], 6, BUTTON, 19)
    back.tape([(-31, 321), (-24, 356)], 11, STITCH, 21)
    back.stud(-24, 355, 5, 24)
    back.tape([(-96, 454), (0, 472), (96, 454)], 14, BUTTON, 8)
