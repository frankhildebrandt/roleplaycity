"""Arcaded shopfront, rendered gable and kitchen chimney. One origin at the front threshold."""

from math import cos, pi, sin

import greenware as gw

from examples.cladding import open_box
from palette import (BACK, BRASS, BRICK, CLAY, COFFEE, CREAM, GOLD, HALF, HEIGHT,
                     HONEY, INK, IRON, MOSS, OAK, PINE, PLASTER, STONE, bond)


def arch(m, x, r, spring, rise):
    """The glazing is open above a solid sill. Brick wedges follow the elliptical head."""
    n = (18, 12, 8)[m.lod]

    def edge(i, trim=0):
        a = i*pi/n
        return (x + (r+trim)*cos(a), spring + (rise+trim)*sin(a))

    def arch_piece(paint, points, depth, y):
        m.put(paint, gw.loft([points], depth, axis="-y", at=(0, y, 0)))

    for i in range(n):
        a, b = edge(i), edge(i+1)
        arch_piece(PLASTER, [a, (a[0], 3.36), (b[0], 3.36), b], .30, .15)
        if m.near:
            arch_piece(CLAY if i % 2 else BRICK, [a, edge(i, .21), edge(i+1, .21), b], .117, -.15)
    for side in (-1, 1):
        m.box(PINE, (x+side*(r-.05), 0, (spring+.77)/2), (.10, .22, spring-.77))
        if m.near:
            m.box(CREAM, (x+side*(r+.10), -.198, (spring+.77)/2), (.20, .096, spring-.77))
            m.box(STONE, (x+side*(r+.10), -.23, spring), (.30, .16, .126))
    for z in (.81, spring):
        m.box(PINE, (x, 0, z), (2*r-.2, .22, .08))
    m.box(CREAM, (x, -.092, .704), (2*r+.51, .58, .132))
    m.rail(PINE, [(a, 0, b) for a, b in (edge(i, -.043) for i in range(n+1))], .061)
    if m.near:
        for i in (-1, 0, 1):
            m.box(MOSS, (x+i*r*.53, 0, (spring+.81)/2), (.047, .104, spring-.885))
        for i in (2, 4, 6, 8, 10):
            a = pi*i/12
            m.rail(BRASS, [(x, -.03, spring), (x+(r-.062)*cos(a), -.03, spring+(rise-.06)*sin(a))], .024)
        m.disc(GOLD, (x, -.09, spring), .115, .072, "+y", 16)
        m.box(CREAM, (x, -.224, spring+rise+.105), (.201, .163, .287))


def facade(m):
    def wall(a, b, low=0, high=HEIGHT):
        at, size = ((a+b)/2, 0, (low+high)/2), (b-a, .3, high-low)
        m.solid(f"bay_{len(m.boxes)}", at, size)
        m.box(PLASTER, at, size)

    left = -HALF
    for x in (-6.85, -3.27, 0, 3.27, 6.85):
        r = 1.30 if x else 1.18
        wall(left, x-r)
        if x:
            wall(x-r, x+r, 0, .77)
            wall(x-r, x+r, 3.36)
            arch(m, x, r, 2.35, .744)
        else:
            wall(-r, r, 2.66)
            m.box(BRASS, (0, 0, .012), (2*r, .40, .024))
            m.box(PINE, (0, -.048, 2.744), (2.79, .434, .168))
        left = x+r
    wall(left, HALF)
    for side in (-1, 1):
        m.box(PINE, (side*1.29, -.033, 1.33), (.22, .40, 2.66))
        m.box(INK, (side*5.09, -.179, .238), (7.82, .058, .476))
        m.box(MOSS, (side*5.14, -.226, .518), (7.73, .152, .084))
        if m.near:
            for x in (1.29, 5.06, 8.70):
                m.box(PINE, (side*x, -.216, 1.81), (.202, .212, 3.62))
                m.box(BRASS, (side*x, -.33, 1.88), (.038, .016, 2.97))
                for z in (.273, 3.565):
                    m.box(MOSS, (side*x, -.25, z), (.318, .25, .234))
                    m.box(GOLD, (side*x, -.272, z+.118), (.347, .22, .039))


def sides(m):
    """Repeat the running bond on the flanks, with two recessed dining windows on each side."""
    for side in (-1, 1):
        def panel(a, b, low=0, high=HEIGHT):
            y, z, span, h = (a+b)/2, (low+high)/2, b-a, high-low
            at, size = (side*8.85, y, z), (.30, span, h)
            m.solid(f"sides_{len(m.boxes)}", at, size)
            m.put(CREAM, open_box(size, "+x" if side == 1 else "-x", at=at))
            m.panel(bond, (side*9, y, z), span, h, (0, 0, side*90), (span/2.1, h/1.26))

        panel(-.15, 1)
        panel(3.21, 4.14)
        panel(6.39, BACK+.3)
        for a, b in ((1, 3.21), (4.14, 6.39)):
            panel(a, b, high=1.19)
            panel(a, b, low=2.86)
            y = (a+b)/2
            m.box(STONE, (side*8.88, y, 1.16), (.56, b-a+.26, .12))
            for z in (1.24, 2.81):
                m.box(PINE, (side*8.83, y, z), (.18, b-a, .096))
            if m.near:
                for pos in (a+.04, y, b-.04):
                    m.box(PINE, (side*8.83, pos, 2.024), (.155, .08, 1.466))
                m.box(PINE, (side*8.83, y, 2.48), (.15, b-a, .054))
                for pos in (a-.253, b+.253):
                    m.box(MOSS, (side*9.056, pos, 2.05), (.112, .442, 1.72))
                    for z in (1.39, 2.71):
                        m.box(IRON, (side*9.125, pos, z), (.026, .40, .055))
    size, at = (2*HALF, .30, HEIGHT), (0, BACK+.15, HEIGHT/2)
    m.solid("rear", at, size)
    m.put(CREAM, open_box(size, "+y", at=at))
    m.panel(bond, (0, BACK+.30, HEIGHT/2), 2*HALF, HEIGHT, (0, 0, 180), (8, 3))


def roof(m):
    """A low tiled pitch sits behind the stepped false front. The flue lines up with the oven."""
    at, size = (0, 7.625, HEIGHT+.11), (18.12, 15.64, .22)
    m.solid("roof", at, size)
    m.box(CREAM, at, size)
    m.box(PINE, (0, -.225, 3.876), (18.42, .60, .198))
    m.box(STONE, (0, -.273, 4.022), (18.56, .674, .096))
    profile = [(-9.18, 0), (0, 1.82), (9.18, 0), (9.18, .16), (0, 1.98), (-9.18, .16)]
    m.put(CLAY, gw.loft([profile], 15.82, axis="-y", at=(0, 15.57, 4)))
    for y in (.22, 15.36):
        m.put(PLASTER, gw.loft([[(-9.16, 0), (9.16, 0), (0, 1.82)]], .32, axis="-y", at=(0, y, 4)))
    for i, w in enumerate((6.10, 4.64, 3.54, 2.28)):
        z = 4.07+i*.58
        m.box(BRICK, (0, -.247, z+.29), (w, .376, .58))
        m.box(CREAM, (0, -.261, z+.58), (w+.178, .472, .096))
    m.box(IRON, (1.26, 10.96, 5.47), (.82, .86, 2.64))
    m.box(BRICK, (1.26, 10.96, 6.72), (1.045, 1.073, .16))
    for x in (.995, 1.525):
        m.disc(CLAY, (x, 10.96, 7.01), .189, .436)
        m.disc(INK, (x, 10.96, 7.22), .146, .025)
    if m.near:
        for i in range(-19, 20):
            x = i*.466
            m.disc(BRICK, (x, 7.66, 5.98-abs(x)*1.82/9.18), .057, 15.86, "+y", 8)
        for y in (.55, 3.65, 6.80, 8.99, 11.49, 14.56):
            m.box(COFFEE, (0, y, HEIGHT-.11), (2*HALF, .192, .22))
            if m.fine:
                m.box(HONEY, (0, y, HEIGHT-.226), (2*HALF, .126, .012))
        for x in (-8.54, -5.08, -1.60, 1.60, 5.08, 8.54):
            m.box(OAK, (x, (BACK+.15)/2, HEIGHT-.048), (.164, BACK-.15, .096))


def shell(m):
    facade(m)
    sides(m)
    roof(m)
