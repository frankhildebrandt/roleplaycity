"""Folded standing-seam roofs with plumb edges, trimmed verges and capped chimney stacks."""

import greenware as gw

from examples.cladding import FACES
from finishes import ASH, CHERRY, INK, SLATE, TIN, WHITE


def slope(m, paint, a, b, front, rear, za, zb, thickness):
    """Keep the end cuts vertical so adjacent strips meet along their edges."""
    corners = ((a, front, za), (b, front, zb), (b, rear, zb), (a, rear, za))
    points = [*corners, *((x, y, z+thickness) for x, y, z in corners)]
    triangles = []
    for i, j, k, l in FACES.values():
        triangles.extend(((i, j, k), (i, k, l)))
    m.put(paint, gw.mesh(points, triangles, crease_deg=25))


def seam(m, left, right, front, rear, za, zb, count):
    if not m.fine:
        return
    for i in range(1, count):
        x = left+(right-left)*i/count
        z = za+(zb-za)*i/count
        m.box(SLATE, (x, (front+rear)/2, z+.019), (.028, rear-front-.04, .048))


def stack(m, x, y, base, top, modern=False):
    colour = SLATE if modern else CHERRY
    width = .91 if modern else .56
    m.box(colour, (x, y, (base+top)/2), (width, .68, top-base))
    m.box(INK, (x, y, top+.054), (width+.112, .79, .108))
    if m.near:
        m.box(WHITE, (x, y, top-.116), (width+.03, .71, .066))
        for side in (-1, 1):
            m.disc(INK, (x+side*width*.26, y, top+.232), .098, .248, sides=12)
            m.disc(SLATE, (x+side*width*.26, y, top+.371), .132, .03, sides=12)


def gable(m, h, finish):
    r, base = h.width/2, h.ceiling+.12
    peak = base+h.rise
    for y, indices in ((0, (0, 1, 2)), (h.depth, (0, 2, 1))):
        points = [(-r, y, base), (r, y, base), (0, y, peak)]
        m.put(finish, gw.mesh(points, [indices], uv0=[(x/3.2, -z/1.44) for x, _, z in points]))
    for a, b, za, zb in ((-r, 0, base, peak), (0, r, peak, base)):
        slope(m, INK, a, b, -.44, h.depth+.36, za, zb, .16)
        seam(m, a, b, -.44, h.depth+.36, za+.16, zb+.16, 10)
        slope(m, WHITE, a, b, -.54, -.44, za-.115, zb-.115, .27)
        if m.near:
            slope(m, WHITE, a, b, h.depth+.36, h.depth+.44, za-.08, zb-.08, .235)
            slope(m, SLATE, a, b, -.575, -.54, za+.095, zb+.095, .068)
    m.disc(SLATE, (0, h.depth/2-.06, peak+.145), .108, h.depth+1.068, "+y", 16)
    x = -1.42 if h.entry > 0 else 1.68
    stack(m, x, h.depth*.37, peak-h.rise*.61, peak+.31)


def wing(m, h, side):
    """The two independent lean-to roofs share their low edge over the party wall."""
    r, base = h.width/2, h.ceiling+.12
    high = base+(1.54 if side < 0 else 1.21)
    a, b = (-r-.53, r) if side < 0 else (-r, r+.53)
    za, zb = (high, base) if side < 0 else (base, high)
    for y, reverse in ((0, False), (h.depth, True)):
        triangle = [(-r, y, base), (r, y, base), (side*r, y, high-(high-base)*.53/(b-a))]
        m.put(SLATE, gw.mesh(triangle, [(0, 2, 1) if reverse else (0, 1, 2)]))
    edge = high-(high-base)*.53/(b-a)
    m.panel(SLATE, (side*r, h.depth/2, (edge+base)/2), h.depth, edge-base, (0, 0, 90*side))
    slope(m, INK, a, b, -1.32, h.depth+.95, za, zb, .216)
    slope(m, WHITE, a, b, -1.44, -1.32, za-.021, zb-.021, .24)
    seam(m, a, b, -1.32, h.depth+.95, za+.216, zb+.216, 21)
    if m.near:
        slope(m, ASH, a, b, -1.435, -1.31, za-.083, zb-.083, .062)
        count = 35
        for i in range(1, count):
            x = -r+h.width*i/count
            top = za+(zb-za)*(x-a)/(b-a)
            if top > base+.16:
                m.box(ASH if i % 3 else TIN, (x, -.054, (top+base)/2),
                      (.049, .108, top-base-.03))
    stack(m, side*4.86, 5.94, base+.62, high+.56, True)
