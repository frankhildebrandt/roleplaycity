"""Outdoor layers and the fictional island watch's quilted equipment vest."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .badges import Badge
from .facings import fold, points


def buckle(panel, x, y, lift=15):
    """Run a tongue across a rectangular metal slider on the webbing."""
    for sign in (-1, 1):
        panel.tape([(x + sign * 18, y - 16), (x + sign * 18, y + 16)], 6, BUTTON, lift)
        panel.tape([(x - 18, y + sign * 14), (x + 18, y + sign * 14)], 6, BUTTON, lift)
    panel.tape([(x - 14, y), (x + 8, y)], 6, BUTTON, lift + 3)


def safari(front, back):
    """Shape the waist with a belted back and leave one open chest pocket for a pen."""
    for side in (-1, 1):
        points(front, side)
        front.pocket(side * 116, 95, 63, 91, side > 0)
        front.pocket(side * 117, 332, 89, 113)
        front.tape([(side * 62, 280), (side * 148, 281)], 39, BAND, 8)
        front.tape([(side * 132, 246), (side * 132, 317)], 18, STITCH, 13)
        back.tape([(side * 134, 64), (side * 60, 110), (side * 33, 248)], 7, STITCH)
    buckle(front, 88, 280)
    back.tape([(-148, 281), (148, 281)], 39, BAND)
    for x in (-102, 102):
        back.tape([(x, 245), (x, 317)], 20, STITCH, 11)


def parka(front, back):
    """Overlap a rain flap and secure the wind placket with large offset snaps."""
    for side in (-1, 1):
        edge = fold(front, side, [(35, 91, 128), (60, 93, 150), (89, 94, 151),
                                  (113, 90, 151), (143, 87, 118), (157, 85, 91)], CLOTH)
        front.tape(edge[-3:], 8, BAND, 14)
        front.stud(side * 99, 132, 7, 17)
        front.pocket(side * 131, 347, 89, 121)
        front.tape([(side * 96, 307), (side * 109, 328)], 6, BUTTON, 12)
        front.stud(side * 94, 306, 9, 15)
    for x, y in ((81, 77), (72, 179), (63, 281), (67, 383), (85, 485)):
        front.stud(x, y, 8)
    back.tape([(-153, 217), (0, 248), (153, 217)], 22)


def peaks(badge):
    """Piece a snow line and low sun into a pair of angular peaks."""
    badge.stripe([(-119, 43), (-45, -54), (21, 28), (63, -32), (120, 43)], 17, BAND, 10)
    badge.stripe([(-77, -7), (-57, -1), (-46, -13), (-21, -2)], 9, BUTTON, 13)
    badge.dot(31, -49, 18)
    badge.stripe([(-109, 67), (110, 67)], 8, STITCH)


def fleece(front, back):
    peaks(Badge(back, 0, 217))
    peaks(Badge(front, 124, 144, 0.26))
    front.zip((-103, 105), (-113, 207))
    for side in (-1, 1):
        front.tape([(side * 99, 399), (side * 148, 302)], 24, BAND)
        front.tape([(side * 99, 399), (side * 148, 302)], 6, STITCH, 12)


def beacon(badge):
    """An island light on a low dune with two beams and a row of breaking waves."""
    badge.fill([(-46, -11, 11), (-14, -15, 15), (19, -20, 20), (35, -23, 23)], BUTTON, 17)
    badge.fill([(-19, -15, 15), (-1, -18, 18)], STITCH, 21)
    badge.stripe([(-26, -48), (26, -48)], 10, BAND, 19)
    badge.dot(0, -66, 12, 21)
    for side in (-1, 1):
        badge.stripe([(side * 27, -63), (side * 95, -43)], 10, BUTTON, 19)
        edge = [(4, -93), (67, -82), (108, -67), (108, 38), (91, 73), (4, 102)]
        badge.stripe([(side * x, y) for x, y in edge], 6, BAND, 20)
    badge.stripe([(-98, 39), (-35, 29), (35, 29), (98, 39)], 11, BAND, 20)
    x = np.linspace(-88, 88, 16)
    badge.stripe(np.column_stack((x, 62 + 7 * np.cos(x * 0.091))), 9, BUTTON, 19)


def watch(front, back):
    """Hang independent equipment pouches from shoulder straps and a ladder of webbing."""
    for side in (-1, 1):
        x = side * 111
        line = np.linspace((x, -18), (x, 205), 17)
        front.patch(line - [18, 0], line + [18, 0], BAND, 7)
        for offset in (-12, 12):
            front.tape([(x + offset, -15), (x + offset, 95)], 3, STITCH, 11)
            back.tape([(x + offset, -12), (side * 129 + offset, 165), (side * 125 + offset, 218)], 3, STITCH, 15)
        buckle(front, x, 63, 20)
        front.tape([(side * 68, 205), (side * 153, 205)], 26, BAND, 14)
        front.pocket(x, 239, 81, 125)
        front.tape([(x, 287), (x, 359)], 16, STITCH, 16)
        back.tape([(x, -12), (side * 129, 165), (side * 114, 385)], 34, BAND, 11)
    front.pocket(-112, 103, 68, 76)
    front.tape([(86, 145), (144, 145)], 61, STITCH, 14)
    beacon(Badge(front, 115, 145, 0.26))
    beacon(Badge(back, 0, 135, 0.92))
    for y in (246, 297, 348):
        back.tape([(-148, y), (148, y)], 22, STITCH, 16)
        for x in (-72, 0, 72):
            back.tape([(x, y - 16), (x, y + 16)], 19, BAND, 20)
