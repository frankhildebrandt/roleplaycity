"""Two plastered storeys, an oriel above the door and a slate mansard with copper trim."""

from math import cos, pi, sin

import greenware as gw

from materials import (AMBER, BRASS, CELADON, COPPER, CREAM, IRON, MOSS, PLASTER, SLATE, UMBER, upper)
from walls import between, inset, polygon, skirt

FIRST, EAVES, BREAK, TOP = 4, 10.2, 12.9, 13.5


def solids(m, outline):
    """Two upright boxes and one turned slab cover the storeys above the chamfered corner."""
    left, right = min(x for x, _ in outline), max(x for x, _ in outline)
    depth, cut = max(y for _, y in outline), outline[-1][1]
    inner = left+cut
    high = TOP-3.6
    m.solid("oben", ((inner+right)/2, depth/2, 3.6+high/2), (right-inner, depth, high))
    m.solid("oben_markt", (left+cut/2, (cut+depth)/2, 3.6+high/2), (cut, depth-cut, high))
    if m.fine:
        slab = gw.box(4.3, 1.6, high, at=(left+cut/2+.56, cut/2+.56, 3.6+high/2), turn=(0, 0, -45))
        m.boxes["oben_ecke"] = gw.draw(slab)


def band(m, paint, outline, low, high, reach):
    """Follow the street fronts and the yard, never the wall shared with the neighbour."""
    for a, b in zip(outline, outline[1:]+outline[:1]):
        if a[0] == b[0] == max(x for x, _ in outline):
            continue
        run = between(m, "band", a, b)
        street = run.length < 16 or a[1] == 0
        run.box(paint, -reach*.4 if street else 0, run.length+(reach*.4 if a[1] else 0), low, high, -reach, .05)


def dormer(run, u):
    """Dormers sit in the lower slope, with the gutter running on below them."""
    run.box(CREAM, u-.62, u+.62, EAVES+.3, EAVES+1.9, .34, 1.6)
    run.box(COPPER, u-.76, u+.76, EAVES+1.9, EAVES+2.02, .24, 1.7)
    run.box("#50666f", u-.44, u+.44, EAVES+.5, EAVES+1.72, .32, .36)
    if run.m.near:
        run.box(CREAM, u-.025, u+.025, EAVES+.5, EAVES+1.72, .305, .36)
        run.box(CREAM, u-.44, u+.44, EAVES+1.24, EAVES+1.29, .305, .36)


def oriel(m, corner):
    """Five sides of an octagon lean out over the entrance below a small copper dome."""
    x, y = corner.point(corner.length/2, .34)
    r, n = 1.34, 8
    ring = [(r*cos(2*pi*(i+.5)/n-pi/4), r*sin(2*pi*(i+.5)/n-pi/4)) for i in range(n)]

    def drum(paint, low, high, grow=1):
        m.put(paint, gw.loft([[(a*grow, b*grow) for a, b in ring]], high-low, at=(x, y, low), crease_deg=20))

    drum(PLASTER, 4.25, 10.35)
    for low, high, paint, grow in ((3.72, 4.0, UMBER, .62), (4.0, 4.28, CELADON, .86), (4.28, 4.42, MOSS, 1.05),
                                   (7.15, 7.32, CELADON, 1.05), (10.25, 10.5, MOSS, 1.1)):
        drum(paint, low, high, grow)
    for i in range(n):
        a, b = ring[i], ring[(i+1) % n]
        out = between(m, "erker", (x+a[0], y+a[1]), (x+b[0], y+b[1]))
        if (a[0]+b[0])+(a[1]+b[1]) > .2:
            continue
        for low in (4.75, 7.65):
            out.box(CREAM, .14, out.length-.14, low-.08, low+2.18, -.03, 0)
            out.box("#4b626c", .23, out.length-.23, low, low+2.08, -.045, 0)
            if m.near:
                mid = out.length/2
                out.box(CREAM, mid-.02, mid+.02, low, low+2.08, -.06, 0)
                out.box(CREAM, .23, out.length-.23, low+1.42, low+1.46, -.06, 0)
    m.lathe(COPPER, (x, y, 10.5), [(1.5, 0), (1.5, .1), (1.42, .5), (1.16, 1), (.72, 1.42), (.34, 1.72),
                                   (.2, 2.1), (.3, 2.32), (.16, 2.62), (.04, 3.3), (.001, 3.5)], 24)
    if m.near:
        m.oval(BRASS, (x, y, 14.05), (.13, .13, .13))


def storeys(m, outline):
    solids(m, outline)
    runs = {}
    sides = list(zip(outline, outline[1:]+outline[:1]))
    for name, (a, b), bays in zip(("nord", "mauer", "hof", "markt", "ecke"), sides, (5, 0, 6, 2, 0)):
        run = runs[name] = between(m, name, a, b)
        if not bays:
            run.box(PLASTER, 0, run.length, 3.6 if name == "mauer" else FIRST, EAVES, 0, .2)
            continue
        x, y = run.point(run.length/2, 0)
        m.panel(upper, (x, y, (FIRST+EAVES)/2), run.length, EAVES-FIRST, (0, 0, run.yaw), (bays, 2))
        if not m.near or name == "hof":
            continue
        step, height = run.length/bays, (EAVES-FIRST)/2
        for i in range(bays):
            for j in range(2):
                u, sill = step*(i+.5), FIRST+height*(j+.155)
                run.box(CREAM, u-step*.21, u+step*.21, sill-.05, sill+.05, -.12, 0)
                if m.fine:
                    run.box(CREAM, u-step*.2, u+step*.2, sill+2.09, sill+2.18, -.07, 0)
                    run.box(IRON, u-step*.19, u+step*.19, sill+.24, sill+.27, -.2, -.18)
                    run.box(AMBER, u-step*.19, u+step*.19, sill+.05, sill+.19, -.25, -.1)
                    run.box(MOSS, u-step*.18, u+step*.18, sill+.19, sill+.3, -.23, -.12)
    polygon(m, PLASTER, outline, 3.6, 1, False)
    band(m, CREAM, outline, 3.6, 4, .1)
    band(m, CELADON, outline, 3.9, 4.06, .17)
    band(m, CREAM, outline, EAVES-.12, EAVES+.06, .24)
    band(m, COPPER, outline, EAVES+.06, EAVES+.18, .3)
    low, high = outline, inset(outline, 1.15)
    skirt(m, SLATE, low, high, EAVES+.1, BREAK)
    skirt(m, COPPER, high, inset(high, .12), BREAK, BREAK+.14)
    skirt(m, SLATE, inset(high, .12), inset(high, 2.4), BREAK+.14, TOP)
    polygon(m, SLATE, inset(high, 2.4), TOP, 1)
    for name, count in (("nord", 5), ("markt", 2), ("hof", 4)):
        run = runs[name]
        for i in range(count):
            dormer(run, run.length*(i+.5)/count)
    m.box(AMBER, (6.4, 7.6, 13.6), (.8, 1.3, 2.4))
    m.box(CREAM, (6.4, 7.6, 14.85), (.94, 1.44, .14))
    oriel(m, runs["ecke"])
