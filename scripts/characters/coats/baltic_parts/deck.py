"""Short technical layers and light jackets for the boatyard."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from ..badges import Badge
from ..facings import fold, points


def slider(front, x, y):
    """Leave a short pull hanging from the lower stop of an open zip."""
    front.tape([(x, y), (x + 8, y + 24)], 10, BUTTON, 11)
    front.stud(x, y, 7, 15)


def regatta(front, back):
    """Keep the pocket zips clear of a diagonal sail panel and a short throat strap."""
    slider(front, 66, 353)
    for side in (-1, 1):
        front.zip((side * 132, 235), (side * 88, 339))
        back.tape([(side * 132, 172), (side * 89, 328)], 8, BAND)
    front.tape([(-84, 19), (-138, 36)], 24, CLOTH, 8)
    front.stud(-94, 22, 8, 15)
    front.zip((92, 161), (140, 180))
    back.tape([(-43, -4), (-43, 61)], 6, STITCH)
    pennant = np.linspace([-37, 5], [44, 30], 6)
    back.patch(pennant, np.linspace([-37, 45], [44, 34], 6), CLOTH, 9)


def shipyard(front, back):
    """Give the sailmaker a rule pocket, a double pen sleeve and a hanging loop."""
    for side in (-1, 1):
        points(front, side)
        front.pocket(side * 117, 316, 74, 113, False)
        back.tape([(side * 132, 78), (side * 96, 238), (side * 125, 412)], 12, BAND)
        back.tape([(side * 115, 77), (side * 80, 238), (side * 109, 412)], 4, STITCH)
    front.pocket(-112, 121, 55, 119, False)
    for x in (-123, -102):
        front.tape([(x, 92), (x, 117)], 9, BUTTON, 11)
    front.tape([(-112, 127), (-112, 235)], 5, STITCH, 15)
    front.pocket(121, 102, 58, 81)
    front.tape([(102, 349), (102, 427)], 5, STITCH, 15)
    for x, y in ((81, 64), (79, 156), (74, 248), (73, 340), (85, 432)):
        front.stud(x, y, 7)
    back.tape([(-29, 68), (0, 40), (29, 68)], 13, BAND, 9)
    for x in (-27, 27):
        back.stud(x, 66, 6, 14)


def spinnaker(badge):
    """Piece a filled sail, a slim jib and a long keel above a single wake."""
    badge.fill([(-108, -13, -9), (-84, -45, -14), (-55, -66, -17), (-24, -77, -19),
                (7, -80, -23), (36, -75, -28), (49, -66, -29)], BAND)
    badge.fill([(-82, 6, 9), (-47, 3, 32), (-11, -2, 57), (22, -9, 78), (43, -13, 90)], STITCH)
    badge.stripe([(-19, 53), (2, -105)], 6, BUTTON, 13)
    badge.stripe([(-96, 65), (-62, 82), (54, 74), (111, 54)], 16, BAND)
    badge.stripe([(-104, 100), (-53, 105), (27, 98)], 6, STITCH)
    badge.dot(71, -67, 16)


def cutter(front, back):
    """Repeat the back's twin sails on the breast of the vest."""
    slider(front, 61, 321)
    spinnaker(Badge(back, 0, 143, 0.94))
    spinnaker(Badge(front, 107, 101, 0.24))
    front.zip((-103, 69), (-122, 178))
    for side in (-1, 1):
        fold(front, side, [(202, 76, 84), (227, 75, 110), (251, 73, 138),
                           (289, 71, 139), (323, 73, 135)], BAND)
        front.tape([(side * 83, 203), (side * 137, 251)], 9, STITCH, 12)
        front.stud(side * 126, 241, 6, 16)
        back.tape([(side * 126, 313), (side * 74, 327)], 24, BAND)
        back.stud(side * 81, 325, 7, 11)


def pontoon(front, back):
    """Cut the pocket tops parallel to the sloping hem and bind the left shoulder in twill."""
    for side in (-1, 1):
        x = np.array([92, 143]) * side
        top = np.column_stack((x, 283 - 0.23 * x))
        bottom = top + [0, 96]
        left, right = np.linspace(top, bottom, 6).transpose(1, 0, 2)
        front.patch(left, right, CLOTH, 9)
        front.tape(top, 18, BAND, 14)
        front.tape(bottom, 5, STITCH, 12)
        front.stud(*top[1], 6, 19)
    edge = fold(front, -1, [(-42, 87, 119), (-14, 80, 147), (17, 82, 159),
                            (52, 86, 145), (88, 94, 100)], BAND, 9)
    front.tape(edge, 5, STITCH, 13)
    for x, y in ((-101, 56), (-94, 132), (-83, 208)):
        front.stud(x, y, 8, 15)
    front.tape([(111, 128), (147, 120)], 19, STITCH)
    back.tape([(-144, 131), (144, 65)], 34, BAND)
    back.tape([(-144, 161), (144, 95)], 6, STITCH)
    back.tape([(-98, 141), (-93, 164), (-69, 173), (-55, 155), (-58, 132)], 11, BUTTON, 11)
