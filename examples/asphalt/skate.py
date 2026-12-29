"""Curved transition ramps, central funbox and the polished riding area at Betonbucht."""

from math import cos, pi, sin

import greenware as gw

from fixtures import quad, slab
from paint import BONE, GOLD, INK, MINT, ORANGE, SEA, STEEL, TEAL, ZINC, concrete


def court(m):
    slab(m, concrete, -18, 18, 0, 24, 6)
    for side in (-1, 1):
        m.box(SEA, (side*16.85, 11.6, .004), (.18, 20.86, .008))
        m.box(SEA, (side*9.68, 1.261, .004), (14.17, .18, .008))
        if m.near:
            for i in range(5):
                m.box(ORANGE, (side*(3.25+i*.61), 1.69, .004), (.35, .29, .008), turn=(0, 0, side*26))
    if m.near:
        n = 48 if m.fine else 24
        for radius, colour in ((7.72, SEA), (7.94, BONE)):
            def arc(i, r):
                a = 2*pi*i/n
                return cos(a)*r, 9.5+sin(a)*(r-1.87), .006
            for i in range(n):
                quad(m, colour, [arc(i, radius), arc(i+1, radius),
                                 arc(i+1, radius-.117), arc(i, radius-.117)])


def profile(m, points, width, colour):
    """Sweep a piecewise deck. Keep the concrete UVs continuous from lip to lip."""
    half = width/2
    for (x, h), (u, k) in zip(points, points[1:]):
        face = [(x, -half, h), (u, -half, k), (u, half, k), (x, half, h)]
        uv = [(x/4, 0), (u/4, 0), (u/4, width/4), (x/4, width/4)]
        m.put(concrete, gw.mesh(face, [(0, 1, 2), (0, 2, 3)], uv0=uv))
        for side in (-1, 1):
            y = side*half
            edge = [(x, y, -.01), (u, y, -.01), (u, y, k), (x, y, h)]
            quad(m, colour, edge if side == -1 else edge[::-1])
            if m.near:
                v = side*(half+.006)
                stripe = [(x, v, h*.55), (u, v, k*.55), (u, v, k*.68+.002), (x, v, h*.68+.002)]
                quad(m, MINT if colour == SEA else GOLD, stripe if side == -1 else stripe[::-1])
    if m.near:
        for side in (-1, 1):
            m.rail(ZINC, [(x, side*(half-.048), h+.011) for x, h in points], .045, sides=8)


def transition(m):
    """Place the same mould twice, half a turn apart. +X is the high end."""
    n = (16, 8, 4)[m.lod]
    points = [(4.2*i/n, 2.1*(i/n)**2) for i in range(n+1)] + [(5.7, 2.1)]
    profile(m, points, 7.6, SEA)
    quad(m, TEAL, [(5.7, -3.8, 0), (5.7, 3.8, 0), (5.7, 3.8, 2.1), (5.7, -3.8, 2.1)])
    m.disc(ORANGE, (4.2, 0, 2.112), .063, 7.64, "+y", 12)
    m.solid("back", (5.622, 0, 1.6), (.156, 7.6, 3.2))
    for side in (-1, 1):
        for i, (start, end) in enumerate(((.86, 2), (2, 2.93), (2.93, 3.64), (3.64, 4.2))):
            height = 2.1*(end/4.2)**2+.076
            m.solid(f"side_{side}_{i}", ((start+end)/2, side*3.753, height/2), (end-start, .109, height))
        m.solid(f"top_{side}", (4.936, side*3.741, 1.6), (1.524, .12, 3.2))
        m.box(ORANGE, (4.917, side*3.728, 3.182), (1.516, .086, .086))
        for x in (4.225, 5.611):
            m.box(INK, (x, side*3.728, 2.635), (.083, .087, 1.102))
    m.box(ORANGE, (5.612, 0, 3.183), (.104, 7.508, .105))
    if m.near:
        for i in range(-2, 3):
            m.box(INK, (5.613, i*1.263, 2.624), (.083, .087, 1.101))
        m.box(INK, (5.618, 0, 2.621), (.072, 7.486, .059))
        for side in (-1, 1):
            m.box(INK, (4.917, side*3.723, 2.621), (1.447, .066, .059))
            m.box(BONE, (4.92, side*3.363, 2.111), (1.378, .101, .011))
    if m.fine:
        for y in (-2.4, -1.2, 0, 1.2, 2.4):
            m.box(ORANGE, (5.722, y, 1.039), (.076, .184, 2.081))
            m.box(INK, (5.617, y, 2.132), (.189, .208, .116))


def funbox(m):
    profile(m, [(-5, 0), (-2.4, .78), (2.4, .78), (5, 0)], 3, ORANGE)
    for side in (-1, 1):
        m.solid(f"flank_{side}", (0, side*1.46, .42), (6.46, .08, .84))
        for sign in (-1, 1):
            m.solid(f"toe_{side}_{sign}", (sign*3.915, side*1.46, .301), (1.37, .08, .602))
        m.box(TEAL, (side*2.345, 0, .786), (.098, 2.88, .012))
    if m.near:
        m.box(TEAL, (0, 1.293, .895), (4.71, .31, .23))
        m.box(ZINC, (0, 1.138, .995), (4.79, .062, .066))
    else:
        m.box(TEAL, (0, 1.293, .901), (4.71, .31, .242))
    m.solid("ledge", (0, 1.293, .916), (4.71, .31, .272))


def grind(m):
    m.solid("rail", (0, 0, .254), (4.82, .156, .508))
    m.disc(ORANGE, (0, 0, .466), .059, 4.82, "+x", 12)
    for x in (-2.211, 0, 2.211):
        m.box(TEAL, (x, 0, .229), (.091, .087, .458))
        if m.near:
            m.box(STEEL, (x, 0, .019), (.239, .26, .038))
        if m.fine:
            for side in (-1, 1):
                m.disc(ZINC, (x, side*.092, .047), .021, .021, sides=6)
