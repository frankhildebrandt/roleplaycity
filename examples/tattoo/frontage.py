"""Recessed display bays, a double-leaf opening and two different window profiles."""

from math import cos, pi, sin

import greenware as gw

from examples.cladding import open_box
from finishes import BONE, BRASS, GOLD, HARBOUR, PAPER, RED, WHITE, clinker


def arch(m, design, x, width):
    """Fill just the spandrels above a shallow elliptical window head."""
    n = m.sides(28)
    radius = width/2
    for side in (-1, 1):
        outline = [(side*radius, 2.19), (side*radius, 2.74), (0, 2.74)]
        outline += [(side*radius*sin(pi*i/(2*n)), 2.19+.55*cos(pi*i/(2*n))) for i in range(1, n)]
        if side < 0:
            outline.reverse()
        m.put(design.plaster, gw.loft([outline], .3, axis="-y", at=(x, .3, 0)))
    if m.near:
        points = [(x+radius*cos(pi*i/n), .02, 2.19+.55*sin(pi*i/n)) for i in range(n+1)]
        m.rail(design.trim, points, .053, sides=10)


def glazing(m, design, x, width):
    """The masonry sill blocks walking while the upper panes keep a clear sightline."""
    dock = design == HARBOUR
    span = 2.74 if dock else 2.19
    if not dock:
        arch(m, design, x, width)
    cap = 2.32 if dock else 2.08
    if m.near:
        m.box(design.trim, (x, .15, cap), (width-.18, .142, .065))
        count = 4 if dock else 3
        for i in range(1, count):
            top = span if dock else 2.64
            m.box(design.trim, (x+width*(i/count-.5), .15, (top+1.13)/2), (.056, .116, top-1.13))
    for sign in (-1, 1):
        m.box(design.trim, (x+sign*(width-.09)/2, .15, (span+1.07)/2), (.09, .258, span-1.07))
    m.box(design.trim, (x, .15, 1.1), (width-.18, .222, .06))
    if m.near:
        m.box(design.timber, (x, .105, 1.046), (width+.155, .465, .081))
        m.box(BRASS, (x, -.133, 1.05), (width+.09, .011, .026))
        m.box(design.trim, (x, -.027, .549), (width+.065, .054, .788))
        m.box(design.accent, (x, -.064, .549), (width-.105, .02, .626))
        if m.fine:
            for i in range(-6, 7):
                m.box(design.trim, (x+i*(width-.21)/13, -.081, .549), (.052, .014, .607))
            for z in (.214, .884):
                m.box(GOLD if dock else BONE, (x, -.062, z), (width-.111, .016, .017))


def facade(m, design):
    dock = design == HARBOUR
    half = design.half
    exterior = clinker if dock else design.plaster

    def wall(name, start, end, low, high):
        x, z = (start+end)/2, (low+high)/2
        w, h = end-start, high-low
        at, size = (x, .15, z), (w, .3, h)
        m.solid(name, at, size)
        hidden = ["-y"]
        if low == 0 or name == "door_head":
            hidden.append("-z")
        if name.startswith("pier"):
            hidden.append("-x" if x > 0 else "+x")
        m.put(design.plaster, open_box(size, *hidden, at=at))
        m.panel(exterior, (x, 0, z), w, h, tiles=(w/2, h/2))

    wall("door_head", -1.1, 1.1, 2.575, 3.48)
    outer, inner = half-.32, 1.88
    for side in (-1, 1):
        for key, a, b, low, high in (("pier", 1.1, inner, 0, 3.48), ("corner", outer, half, 0, 3.48),
                                    ("sill", inner, outer, 0, 1.07), ("head", inner, outer, 2.74, 3.48)):
            start, end = (a, b) if side > 0 else (-b, -a)
            wall(f"{key}_{side}", start, end, low, high)
        glazing(m, design, side*(inner+outer)/2, outer-inner)
        m.box(design.trim, (side*1.178, .162, 1.2875), (.156, .398, 2.575))
        m.box(design.trim, (side*(half+.08), -.058, 1.74), (.235, .116, 3.48))
        if m.near:
            m.box(BRASS, (side*1.18, -.049, 1.29), (.037, .024, 2.54))
            m.put(design.trim, open_box((half-1.34, .096, .136), "-z", "+y",
                                        at=(side*(half+1.26)/2, -.048, .068)))
            if dock:
                m.box(BONE, (side*(inner+outer)/2, -.053, 2.771), (outer-inner+.216, .106, .114))
            if m.fine:
                for z in (.24, .45, 2.16, 2.37, 3.18):
                    m.disc(BRASS, (side*(half+.08), -.117, z), .035, .022, "+y", 10)
    m.box(design.trim, (0, .165, 2.645), (2.54, .412, .14))
    if m.near:
        m.box(BRASS, (0, -.048, 2.636), (2.464, .014, .028))


def canopy(m):
    """A separate striped linen awning with a scalloped, double-sided valance."""
    width, count = 3.06, 9
    m.box("#652B2E", (0, -.055, .408), (width+.058, .11, .13))
    for i in range(count):
        x = (i-(count-1)/2)*width/count
        paint = RED if i%2 == 0 else PAPER
        m.box(paint, (x, -.53, .24), (width/count, 1.024, .053), turn=(19, 0, 0))
        r = width/count/2-.002
        n = m.sides(12)
        outline = [(r, .08), (-r, .08)]
        outline += [(-r*cos(pi*k/n), -.024-.1*sin(pi*k/n)) for k in range(n+1)]
        if m.near:
            m.put(paint, gw.loft([outline], .037, axis="-y", at=(x, -1.005, 0)))
        else:
            m.box(paint, (x, -1.0235, -.01), (2*r, .037, .18))
    if m.fine:
        for sign in (-1, 1):
            x = sign*1.488
            m.rail(BRASS, [(x, -.034, -.222), (x, -.963, .05)], .021)
            m.box(WHITE, (x, -.026, -.192), (.085, .052, .202), .011)
