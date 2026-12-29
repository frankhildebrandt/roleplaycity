"""A four-storey brick frontage above the shop, with a folded slate roof and canvas awnings."""

from math import atan, degrees, hypot, pi, sin, cos

import greenware as gw

from materials import CORAL, FIR, GOLD, HONEY, INK, IVORY, PAPER, SAND, SLATE, WALNUT, window


def roof(m):
    center, rise, run = 8.35, 3.2, 8.6
    pitch = degrees(atan(rise / run))
    for side in (-1, 1):
        m.box(SLATE, (0, center+side*run/2, 18.4), (18.9, hypot(run, rise), .18),
              turn=(-side*pitch, 0, 0))
        points = [(9.2*side, 0, 16.8), (9.2*side, 16.7, 16.8), (9.2*side, center, 19.9)]
        m.put("#9d503b", gw.mesh(points[::side], [(0, 1, 2)]))
        m.box(WALNUT, (side*6.8, 9.5, 19.14), (.75, .88, 2.82))
        if m.near:
            m.box(PAPER, (side*6.8, 9.5, 20.6), (.9, 1.03, .14))
            m.box(INK, (0, center+side*run, 16.75), (18.94, .18, .24))
            for i in range(-6, 7):
                m.box("#536977", (i*1.44, center+side*run/2, 18.492),
                      (.042, hypot(run, rise), .035), turn=(-side*pitch, 0, 0))
    m.box(INK, (0, center, 20), (18.96, .24, .24))


def upper(m):
    m.solid("upper", (0, 8.35, 10.2), (18.4, 16.7, 13.2))
    m.box(IVORY, (0, 8.35, 3.8), (18.44, 16.74, .4))
    for face, size, bays, at in ((0, 18.4, 5, (0, 0, 0)), (180, 18.4, 5, (0, 16.7, 0)),
                                (-90, 16.7, 4, (-9.2, 8.35, 0)), (90, 16.7, 4, (9.2, 8.35, 0))):
        with m.frame(at, face):
            m.panel(window, (0, 0, 10.4), size, 12.8, tiles=(bays, 4))
            if m.near:
                for i in range(bays):
                    x = size*((i+.5)/bays-.5)
                    for j in range(4):
                        m.box(SAND, (x, -.092, 4.71+3.2*j), (.59*size/bays, .19, .12))
                        if m.fine and not face:
                            m.box(PAPER, (x, -.058, 6.66+3.2*j), (2.03, .12, .106))
    m.box(PAPER, (0, 8.35, 4.04), (18.77, 17.04, .16))
    m.box(PAPER, (0, 8.35, 16.64), (18.67, 16.96, .22))
    if m.near:
        for x in (-9.1, 9.1):
            for y in (.1, 16.6):
                m.box(SAND, (x, y, 10.34), (.37, .37, 12.64))
                if m.fine:
                    m.disc(INK, (x*.965, y-.18 if y < 1 else y+.18, 8.3), .063, 16.6, sides=10)
    roof(m)


def awning(m, x):
    """Continuous sloping bands, with a scalloped drop cut separately from each stripe."""
    count = 15 if m.near else 1
    w = 6.3/count
    for i in range(count):
        u, paint = x+(i-(count-1)/2)*w, (CORAL if i % 2 == 0 else PAPER)
        m.box(paint, (u, -.74, 3.13), (w, 1.51, .05), turn=(17, 0, 0))
        if m.fine:
            step = [(w/2*cos(j*pi/8), -.095*sin(j*pi/8)) for j in range(9)]
            m.put(paint, gw.loft([step[::-1]+[(w/2, .15), (-w/2, .15)]], .042,
                                 axis="-y", at=(u, -1.44, 2.768)))
        else:
            m.box(paint, (u, -1.46, 2.813), (w, .042, .21))
    if m.near:
        m.disc(INK, (x, -1.39, 2.866), .027, 6.34, "+x", 10)
        for side in (-1, 1):
            u = x+side*3.06
            m.rail(INK, [(u, .05, 2.45), (u, -1.4, 2.86), (u, .04, 3.29)], .024)
            m.disc(GOLD, (u, -1.38, 2.856), .064, .052, "+x", 10)


def frontage(m):
    def part(paint, x, w, low, high, y=.18, depth=.36):
        at, size = (x, y, (high+low)/2), (w, depth, high-low)
        m.box(paint, at, size)
        m.solid("front_" + str(len(m.boxes)), at, size)

    part(FIR, 0, 2.4, 2.686, 3.6)
    m.box(FIR, (0, .385, 2.78), (2.43, .115, .241))
    for side in (-1, 1):
        m.box(FIR, (side*1.218, .385, 1.339), (.122, .115, 2.678))
        x = side*5.25
        part(FIR, x, 6.3, 0, .38)
        part(FIR, x, 6.3, 2.94, 3.6)
        for u, w in ((1.65, .9), (8.65, .5)):
            part(INK, side*u, w, 0, 3.6)
            if m.near:
                m.box(FIR, (side*u, -.055, 1.55), (w-.105, .12, 3.1))
                m.box(GOLD, (side*u, -.116, 1.47), (w-.263, .014, 2.16))
                m.box(FIR, (side*u, -.128, 1.47), (w-.303, .016, 2.12))
        for dx in (-1.68, 1.68):
            part(FIR, x+dx, .075, .38, 2.94, .185, .19)
        m.box(INK, (x, .18, 2.47), (6.3, .19, .081))
        if m.near:
            m.box(HONEY, (x, .144, .399), (6.33, .410, .064))
            for j in range(-4, 5):
                m.box(FIR, (x+j*.63, .18, 2.724), (.039, .135, .438))
            for i in range(-2, 3):
                m.box(INK, (x+i*1.25, -.012, .202), (1.13, .036, .225))
                m.box(FIR, (x+i*1.25, -.033, .202), (1.065, .012, .167))
        awning(m, x)
    m.box(INK, (0, -.09, 3.68), (18.46, .22, .58))
    m.box(GOLD, (0, -.208, 3.84), (18.44, .025, .04))
