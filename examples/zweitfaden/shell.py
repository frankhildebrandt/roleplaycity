"""One level shop. Positive Y measures depth from the street, Z is height in metres."""

from exterior import frontage, upper
from materials import FIR, GOLD, HONEY, INK, IVORY, JADE, MINT, OAK, PAPER, SAND, WALNUT, boards

DOORS = (-7.1, -3.1, 1.07)


def wall(m, paint, x1, x2, y1, y2, low=0, high=3.6):
    at = ((x1+x2)/2, (y1+y2)/2, (low+high)/2)
    size = (x2-x1, y2-y1, high-low)
    m.box(paint, at, size)
    m.solid("wall_" + str(len(m.boxes)), at, size)


def partitions(m):
    """Leave a pocket between the two painted skins for each 1.32 m sliding leaf."""
    left = -8.9
    for right in (*(x-.66 for x in DOORS), 8.9):
        x, width = (left+right)/2, right-left
        m.solid("pocket_" + str(len(m.boxes)), (x, 10.65, 1.22), (width, .3, 2.44))
        for y in (10.52, 10.78):
            m.box(PAPER, (x, y, 1.22), (width, .04, 2.44))
        if m.near:
            m.box(JADE, (x, 10.48, .54), (width, .042, 1.06))
            m.box(FIR, (x, 10.447, 1.074), (width, .07, .065))
            m.box(INK, (x, 10.445, .065), (width, .062, .105))
        left = right+1.32
    wall(m, PAPER, -8.9, 8.9, 10.5, 10.8, 2.44)
    for x in DOORS:
        for side in (-1, 1):
            y = 10.65+side*.183
            m.box(FIR, (x, y, 2.495), (1.51, .074, .11))
            for u in (-.705, .705):
                m.box(FIR, (x+u, y, 1.227), (.09, .074, 2.426))
                if m.fine:
                    m.box(HONEY, (x+u, y+side*.041, 1.227), (.03, .012, 2.422))
    wall(m, IVORY, -5.45, -5.15, 10.8, 16.4)
    wall(m, PAPER, -1.05, -.75, 10.8, 16.4)
    wall(m, FIR, 5.04, 5.32, 10.8, 12.71)
    wall(m, FIR, 5.04, 5.32, 14.19, 16.4)
    wall(m, FIR, 5.04, 5.32, 12.71, 14.19, 2.23)


def flooring(m):
    up = (-90, 0, 0)
    m.panel(boards, (0, 5.325, .012), 17.8, 10.65, up, (7.5, 4))
    m.panel(boards, (1.8, 13.525, .012), 14.2, 5.75, up, (6, 2.16))
    m.box(IVORY, (-7.1, 13.525, .006), (3.6, 5.75, .012))
    if m.near:
        for i in range(8):
            for j in range(i % 2, 13, 2):
                m.panel(MINT, (-8.675+i*.45, 10.875+j*.45, .014), .439, .439, up)
    m.box(GOLD, (0, .04, .016), (2.4, .08, .016))


def interior(m):
    """Timber beams pick up the window bays. Trim stops above the private mirrors."""
    for side in (-1, 1):
        m.box(FIR, (side*8.88, 5.43, .535), (.044, 10.14, 1.045))
        m.box(HONEY, (side*8.85, 5.43, 1.077), (.115, 10.14, .064))
        m.box(INK, (side*8.85, 5.43, .069), (.11, 10.14, .114))
        m.box(FIR, (side*9.215, 8.35, .406), (.031, 16.7, .812))
        for y in (1.81, 5.58, 9.35):
            m.box(OAK, (side*8.8, y, 1.775), (.206, .196, 3.55))
            m.box(HONEY, (side*8.76, y, 3.246), (.32, .324, .175))
    for y in (1.81, 5.58, 9.35):
        m.box(WALNUT, (0, y, 3.473), (17.81, .226, .269))
        if m.fine:
            m.box(HONEY, (0, y, 3.334), (17.8, .164, .017))
    m.box(JADE, (-7.175, 16.39, .87), (3.45, .032, 1.74))
    m.box(MINT, (-3.1, 16.39, 1.8), (4.1, .032, 3.6))
    m.box(FIR, (7.11, 16.39, 1.8), (3.58, .032, 3.6))
    m.box(SAND, (0, 16.737, .384), (18.42, .075, .768))
    for x in (-7.5, -4.5, -1.5, 1.5, 4.5, 7.5):
        m.box(FIR, (x, 16.747, 2.18), (1.68, .096, .82))
        m.box("#60777e", (x, 16.809, 2.18), (1.51, .045, .645))
        if m.fine:
            m.box(INK, (x, 16.836, 2.18), (.055, .052, .65))


def shell(m):
    flooring(m)
    frontage(m)
    for side in (-1, 1):
        wall(m, PAPER, side*9.05-.15, side*9.05+.15, 0, 16.7)
    wall(m, PAPER, -8.9, 8.9, 16.4, 16.7)
    partitions(m)
    if m.near:
        interior(m)
    upper(m)
