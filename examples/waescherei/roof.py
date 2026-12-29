"""Stepped brick street gable, tiled saddle roof and two zinc dormers."""

from math import atan, degrees, hypot, sqrt

import greenware as gw

from examples.cladding import open_box
from paint import BRASS, BRICK, CLAY, GLASS, INK, IVORY, LINEN, OIL, SLATE, TEAL, pantiles
from wall import HEIGHT, brickwork

EAVES, RIDGE = 3.80, 6.72
HALF, MID = 7.72, 5.75


def gable(m):
    """The centre pediment stands proud of the tiled roof and carries the round shop seal."""
    for i, width in enumerate((6.3, 5.22, 4.14, 3.06, 1.98, .9)):
        x = width / 2
        low, top = EAVES + i * .55, EAVES + (i + 1) * .55
        m.box(BRICK, (0, .035, (top + low) / 2), (width, .82, .55))
        brickwork(m, [(u, -.38, z) for u, z in ((-x, low), (x, low), (x, top), (-x, top))], 0)
        if i < 5:
            for s in (-1, 1):
                m.box(LINEN, (s * (x - .27), -.012, top), (.66, .99, .107))
        else:
            m.box(IVORY, (0, .01, top), (width + .18, .99, .123))
            m.box(INK, (0, 0, top + .09), (.85, .86, .062))
        if m.fine and 1 <= i < 5:
            for s in (-1, 1):
                m.box(IVORY, (s * (x - .26), -.398, low + .22), (.16, .046, .16), turn=(0, 45, 0))
    if m.near:
        for i in range(-1, 2):
            m.box(INK, (.194 * i, -.39, 6.50), (.083, .034, .45 - .12 * abs(i)))
        m.box(LINEN, (0, -.45, 6.2), (.846, .154, .071))


def dormer(m, x):
    m.box(TEAL, (x, 1.92, 4.84), (1.76, 1.58, 1.08))
    m.box(INK, (x, 1.92, 5.44), (2.03, 2.08, .133), turn=(6, 0, 0))
    m.box(IVORY, (x, .94, 5.34), (2.14, .14, .154))
    m.box(OIL, (x, 1.076, 4.88), (1.51, .12, .823))
    if m.near:
        for i in (-1, 0, 1):
            m.box(GLASS, (x + .49 * i, 1.003, 4.88), (.446, .046, .719))
        for i in (-.735, -.245, .245, .735):
            m.box(IVORY, (x + i, .977, 4.88), (.053, .087, .78))
        m.box(IVORY, (x, .959, 4.88), (1.49, .063, .048))
        m.box(LINEN, (x, 1.04, 4.442), (1.9, .34, .092))


def vent(m, sign):
    """A circular attic grille in each brick gable."""
    m.disc(IVORY, (sign * 7.757, MID, 4.98), .548, .106, "+x", 36)
    m.disc(TEAL, (sign * 7.811, MID, 4.98), .463, .041, "+x", 36)
    if m.near:
        for i in range(-4, 5):
            dz = i * .092
            width = 2 * sqrt(.445**2 - dz**2)
            m.box(INK, (sign * 7.843, MID, 4.98 + dz), (.066, width, .044), turn=(0, 27 * sign, 0))


def roof(m):
    """Inset the collision underside by 1 mm so GLB rounding never overlaps the partition heads."""
    m.box(IVORY, (0, MID, HEIGHT + .125), (15.98, 12.59, .25))
    m.solid("ceiling", (0, MID, HEIGHT + .1255), (15.98, 12.59, .249))
    run, rise = 6.43, RIDGE - EAVES
    slope = hypot(run, rise)
    for sign in (-1, 1):
        x = sign * HALF
        brickwork(m, [(x, MID-run, EAVES), (x, MID+run, EAVES), (x, MID, RIDGE)], 1, sign < 0)
        vent(m, sign)
        y = MID + sign * run
        ang = -sign * degrees(atan(rise / run))
        cy, cz = (MID + y) / 2, (RIDGE + EAVES) / 2
        m.put(LINEN, open_box((16.03, slope, .086), "+z", at=(0, cy, cz - .051), turn=(ang, 0, 0)))
        lo, hi = (-8.04, 8.04) if sign == -1 else (8.04, -8.04)
        points = [(lo, y, EAVES), (hi, y, EAVES), (hi, MID, RIDGE), (lo, MID, RIDGE)]
        m.put(pantiles, gw.mesh(points, [(0, 1, 2), (0, 2, 3)], uv0=[(0, 6), (11, 6), (11, 0), (0, 0)]))
        m.box(INK, (0, y, EAVES - .04), (16.15, .16, .16))
        for s in (-1, 1):
            m.box(LINEN, (s * 8, cy, cz), (.15, slope + .10, .183), turn=(ang, 0, 0))
        dormer(m, sign * 5.04)
    m.disc(CLAY, (0, MID, RIDGE), .138, 16.19, "+x")
    gable(m)
    m.box(BRICK, (5.66, 6.3, 6.87), (.78, .93, 1.80))
    m.box(LINEN, (5.66, 6.3, 7.77), (.92, 1.06, .16))
    if m.near:
        for y in (6.08, 6.52):
            m.disc(SLATE, (5.66, y, 7.97), .177, .26)
            m.disc(INK, (5.66, y, 8.12), .208, .068)
        for x in (-7.41, 7.41):
            for side in (-1, 1):
                inner, outer = MID + side * 6.019, MID + side * 6.4
                m.rail(SLATE, [(x, inner, .04), (x, inner, 3.32), (x, outer, 3.61), (x, outer, 3.77)], .075, .079)
                for z in (.38, 2.88):
                    m.disc(BRASS, (x, inner, z), .086, .071, sides=12)
