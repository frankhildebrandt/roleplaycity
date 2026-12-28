"""Linen presses, book spines and a writing desk with a clear knee space."""

from random import Random

from finishes import BERRY, BLUE, BRASS, CHALK, CLAY, FOG, GOLD, GREEN, HONEY, INK, LINEN, OAK, SAGE, TIDE, WALNUT, WOOD, oak


def wardrobe(m):
    m.solid("cabinet", (0, 0, 1.031), (1.19, .602, 2.062))
    m.box(WALNUT, (0, .018, .056), (1.092, .509, .112))
    m.box(GREEN, (0, .017, 1.068), (1.174, .54, 1.912), .016)
    m.box(OAK, (0, 0, 2.055), (1.221, .632, .062), .01)
    if m.near:
        for side in (-1, 1):
            x = side*.289
            m.box(SAGE, (x, -.279, 1.193), (.556, .052, 1.574), .011)
            m.box(FOG, (x, -.317, 1.193), (.474, .027, 1.474), .009)
            m.disc(BRASS, (side*.069, -.346, 1.142), .027, .048, "+y", 12)
            if m.fine:
                for i in range(5):
                    m.box(SAGE, (x+(i-2)*.089, -.334, 1.191), (.015, .009, 1.388))
                m.box(BRASS, (x, -.326, .268), (.118, .031, .024))
        m.box(SAGE, (0, -.281, .261), (1.136, .056, .239), .016)


def dressing(m):
    """Three tall walnut panels, a recessed smoked mirror and bracket pulls."""
    m.solid("case", (0, 0, 1.174), (1.912, .614, 2.348))
    m.box(INK, (0, .012, .057), (1.784, .539, .114))
    m.box(WALNUT, (0, .026, 1.231), (1.908, .552, 2.234), .018)
    m.box("#799699", (0, -.28, 1.223), (.595, .06, 2.154), .014)
    for side in (-1, 1):
        m.framed(WOOD, (.625*side, -.276, 1.223), (.605, .052, 2.161), oak, (.561, 2.117), .01)
        if m.near:
            m.box(BRASS, (.378*side, -.329, 1.181), (.031, .054, .685), .009)
            if m.fine:
                for i in range(5):
                    m.box(WALNUT, (side*(.66+i*.054), -.312, 1.22), (.021, .02, 2.068))
    if m.near:
        for i in (0, 1):
            m.box(FOG, (-.116+.069*i, -.313, 1.636), (.038, .006, .392+.092*i), turn=(0, 29, 0))


def desk(m):
    top = m.box(OAK, (0, 0, .731), (1.55, .676, .058), .014)
    m.top(top, oak)
    m.solid("desk", (0, 0, .38), (1.51, .65, .76))
    m.box(INK, (-.515, 0, .351), (.424, .584, .702), .017)
    for y in (-.258, .258):
        m.box(WALNUT, (.694, y, .351), (.058, .065, .702), .012)
    if m.near:
        m.box(WALNUT, (.189, .254, .563), (.981, .045, .141))
        for i in range(3):
            z = .161 + i*.211
            m.box(TIDE, (-.517, -.315, z), (.398, .046, .194), .01)
            if m.fine:
                m.box(GOLD, (-.517, -.353, z+.037), (.124, .03, .025), .006)


def library(m):
    """Open oak bays with clusters of hardcovers, framed by a single dark carcass."""
    m.solid("shelves", (0, 0, 1.125), (2.183, .39, 2.25))
    m.box(INK, (0, .172, 1.125), (2.18, .046, 2.25))
    for x in (-1.069, 0, 1.069):
        m.box(WALNUT, (x, -.024, 1.125), (.05, .345, 2.25))
    rng = Random(31)
    for side in (-1, 1):
        m.box(WOOD, (side*.5345, -.029, .226), (1.019, .352, .452))
        for i in range(5):
            z = .469+.438*i
            m.box(OAK, (side*.5345, -.037, z), (1.019, .368, .034))
            if i == 4:
                break
            if not m.fine:
                m.box((CLAY, TIDE, GOLD, FOG)[(i+side) % 4], (side*.55, -.045, z+.16), (.781, .224, .286))
                continue
            x = side*.5345-.417
            while x < side*.5345+.344:
                h, w = rng.uniform(.194, .348), rng.uniform(.034, .078)
                paint = rng.choice((BERRY, GREEN, LINEN, TIDE, CLAY, CHALK, GOLD, BLUE, INK))
                m.box(paint, (x+w/2, -.018, z+.017+h/2), (w, .272, h))
                if rng.randrange(3) == 0:
                    m.box(HONEY, (x+w/2, -.157, z+h-.038), (.75*w, .006, .014))
                x += w+.007
        if m.near:
            m.box(BRASS, (side*.115, -.225, .365), (.129, .04, .026))
            for j in range(7):
                m.box(WALNUT, (side*(.261+j*.113), -.213, .22), (.04, .016, .402))
