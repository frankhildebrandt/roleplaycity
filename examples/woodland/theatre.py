"""Farnbogen. A covered timber stage with a tied-back velvet curtain and an open crossover."""

from math import cos, pi, sin

import greenware as gw

from examples.woodland.materials import (
    CEDAR, CREAM, GOLD, IRON, OAK, TEAL, beam, panel, placard, planks, printwork,
)

WINE, RED, BRASS = "#882034", "#B32739", "#D9963B"


def arch(m):
    """Segment the barrel roof more coarsely at distance while keeping the open proscenium."""
    n = (16, 10, 6)[m.lod]
    curve = [(7.82*cos(i*pi/n), 4.77+2.86*sin(i*pi/n)) for i in range(n+1)]
    for a, b in zip(curve, curve[1:]):
        beam(m, TEAL, a, b, 3.63, 8.44, .236, .145)
        beam(m, CEDAR, a, b, -.611, .282, .394)
        if m.near:
            beam(m, GOLD, a, b, -.764, .057, .104)
            beam(m, OAK, a, b, 7.72, .284, .373)
            if m.fine:
                m.disc(CREAM, (a[0], -.809, a[1]), .086, .071, "+y", 10)
    m.solid("canopy", (0, 3.63, 5.364), (15.56, 8.44, .34))
    m.box(CEDAR, (0, .13, 5.394), (15.039, .272, .364))
    if m.near:
        for x in (-5.965, 0, 5.965):
            m.box(CEDAR, (x, -.242, 5.548), (.119, .761, .154))
        for i in range(1, n, 2):
            x, z = curve[i]
            m.box(OAK, (x, 3.63, z-.168), (.162, 8.401, .157))
        for x in (-5.89, -2.99, 0, 2.99, 5.89):
            h = 2.86*(1-(x/7.82)**2)**.5-.742
            m.box(OAK, (x, .12, 5.421+h/2), (.159, .215, h))
    placard(m, (0, -.827, 6.257), (5.412, .174, 1.218),
            printwork("Farnbogen", "W A L D T H E A T E R", TEAL, CREAM, style="italic"), BRASS)
    for x in (-2.32, 2.32):
        m.box(OAK, (x, -.309, 6.427), (.112, .951, .091))
        if m.near:
            m.disc(GOLD, (x, -.936, 6.26), .166, .068, "+y", 7)


def swag(m, centre, width):
    """Pleated scallops are double-sided so the cast can also see them from backstage."""
    n = (28, 12, 6)[m.lod]
    points, faces, hem = [], [], []
    for i in range(n+1):
        a = i/n
        x, y = centre + width*(a-.5), -.256 + (i%2)*.097
        z = 4.955-.812*sin(pi*a)
        points.extend([(x, y, z), (x, y, 5.496)])
        hem.append((x, y-.048, z))
        if i:
            j = i*2
            faces.extend(((j-2, j, j+1), (j-2, j+1, j-1)))
    m.put(RED, gw.mesh(points, faces, two_sided=True, crease_deg=28))
    if m.near:
        m.rail(GOLD, hem, .038, sides=6)
        if m.fine:
            m.disc(BRASS, (centre, -.251, 3.989), .045, .289, sides=7)
            m.oval(GOLD, (centre, -.251, 3.847), (.09, .09, .13), sides=7)


def stage(m):
    m.box(planks("#9D633A", count=29), (0, 3.778, .012), (14.928, 7.634, .024))
    panel(m, planks("#714730", True, 27), (0, 7.486, 2.47), (14.98, .211, 4.94))
    for side in (-1, 1):
        x = side*7.236
        for y in (.16, 4.91, 7.294):
            panel(m, OAK, (x, y, 2.536), (.412, .411, 5.072))
            if m.near:
                for z in (.235, 4.553):
                    m.box(TEAL, (x, y, z), (.538, .537, .288))
        panel(m, planks(CEDAR, True), (x, 2.547, 2.397), (.248, 4.458, 4.794))
        m.box(TEAL, (x, 3.68, 4.924), (.513, 8.38, .346))
        m.solid(f"wing_{'r' if side > 0 else 'l'}", (side*6.166, .614, 2.51), (1.847, .811, 5.022))
        with m.frame((side*6.21, .528, 0)):
            m.drape(WINE, [(.037, 1.039, .482), (.46, .971, .44), (1.987, .614, .31, side*.266),
                           (2.095, .579, .301, side*.26), (3.381, .934, .44),
                           (5.403, 1.409, .489, -side*.31)], 28, pleats=.19)
            if m.near:
                m.drape(GOLD, [(1.908, .664, .355, side*.26), (2.13, .664, .365, side*.26)], 18)
    arch(m)
    for x in (-4.238, 0, 4.238):
        swag(m, x, 4.242)


def bench(m):
    """Two places on a short tangent. The feet extend into the slope below the aisle."""
    m.solid("seats", (0, 0, .42), (1.939, .612, .84))
    for x in (-.738, .738):
        m.box(TEAL, (x, 0, .164), (.151, .457, .53))
        if m.near:
            m.box(TEAL, (x, .26, .602), (.113, .11, .691), turn=(-7, 0, 0))
            if m.fine:
                for z in (.673, .852):
                    m.disc(GOLD, (x, .171, z), .021, .034, "+y", 8)
    if m.near:
        for y in (-.215, -.039, .137):
            m.box(planks("#B06F3F", count=3), (0, y, .437), (1.948, .169, .082), .009)
        for z in (.673, .852):
            m.box(OAK, (0, .218, z), (1.948, .077, .161), .009)
        if m.fine:
            m.box(TEAL, (0, -.061, .197), (1.417, .091, .124))
    else:
        m.box(OAK, (0, -.039, .437), (1.948, .521, .082))
        m.box(CEDAR, (0, .218, .679), (1.948, .077, .493))


def footlight(m):
    m.solid("foot", (0, 0, .183), (.512, .502, .366))
    m.box(IRON, (0, 0, .051), (.496, .487, .102), .018)
    m.box(TEAL, (0, 0, .196), (.472, .387, .224), .018)
    for x in (-.106, .106):
        m.disc(CREAM, (x, -.203, .199), .082, .049, "+y", 12)
        if m.near:
            m.disc(CREAM, (x, 0, .312), .084, .031, sides=12)
    if m.fine:
        for x in (-.178, .178):
            m.disc(GOLD, (x, 0, .326), .014, .03, sides=7)


models = {"wald_buehne": stage, "wald_rangbank": bench, "wald_rampe": footlight}
