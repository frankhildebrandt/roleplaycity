"""Shared paving, the vaulted entrance passage and the old boiler stack."""

from math import cos, pi, sin

from backlot import Front, block
from masonry import carpet
from roofs import quad
from surfaces import BEAM, CREAM, IRON, OXIDE, SAND, STEEL, TAR, ZINC, clinker, quay, setts


def paving(m):
    """Leave a hole under each playable building, with a continuous two-course gutter."""
    def cover(x1, x2, y1, y2):
        carpet(m, setts, x1, x2, y1, y2, .012, (3.4, 2.72))

    cover(-22.74, 22.74, -1.32, 19.65)
    cover(22.05, 22.74, 19.65, 30.95)
    cover(-22.74, 13.35, 19.65, 20.95)
    cover(-22.74, -22.1, 20.95, 30.45)
    cover(-6, 13.35, 20.95, 30.45)
    cover(-22.74, 13.35, 30.45, 30.55)
    cover(-22.74, .55, 30.55, 39.25)
    cover(10.65, 13.35, 30.55, 30.95)
    cover(10.65, 22.74, 30.95, 39.25)
    cover(-22.74, 22.74, 39.25, 39.79)
    if m.near:
        for x, y, length in ((-12.31, 4.65, 11.5), (1.13, 3.6, 9.6), (11.59, 3.61, 9.57),
                             (-4.65, 15.14, 12.59), (5.27, 16.56, 16.28), (11.87, 30, 18.87)):
            m.box(STEEL, (x, y, .014), (.162, length, .012))
            for side in (-1, 1):
                m.box(SAND, (x+side*.117, y, .015), (.072, length, .012))
            if m.fine:
                for k in (-1, 1):
                    v = y+k*length*.372
                    m.box(TAR, (x, v, .022), (.232, .474, .01))
                    for j in range(7):
                        m.box(ZINC, (x, v+.066*(j-3), .028), (.214, .03, .009))


def passage(m):
    """One continuous barrel vault, edged by individual wedge-shaped stones."""
    spring, radius, depth = 2.44, 1.53, 5.96
    for side in (-1, 1):
        m.box(BEAM, (1.67*side, depth/2, spring/2), (.28, depth, spring))
        m.solid(f"side_{side}", (1.665*side, depth/2, spring/2), (.27, depth, spring))
        wall = Front(m, spring, x=1.53*side, outside=-side)
        wall.face(clinker, 0, depth, 0, spring, .021)
        wall.bar(SAND, -.129, depth+.129, spring-.096, spring+.017, .192, .02)
        for y in (-.082, depth+.082):
            m.box(IRON, (1.684*side, y, spring/2+.011), (.309, .162, spring+.017))
            if m.near:
                for j in range(8):
                    m.box(SAND if j % 2 else CREAM, (1.7*side, y, .152+j*.305),
                          (.448, .28, .284))
    segments = (21, 13, 9)[m.lod]
    for i in range(segments):
        def arc(j, y, r=0):
            t = pi*(i+j)/segments
            return (-(radius+r)*cos(t), y, spring+(1.05+r)*sin(t))

        left, right = arc(0, 0), arc(1, 0)
        quad(m, BEAM, [left, arc(0, depth), arc(1, depth), right])
        for y, side in ((0, -1), (depth, 1)):
            a, b = arc(0, y), arc(1, y)
            points = [a, b, (b[0], y, 4.1), (a[0], y, 4.1)]
            quad(m, OXIDE, points if side < 0 else points[::-1])
            if not m.near:
                continue
            def stone(back):
                z = y+back*side
                return [arc(.009, z), arc(.991, z), arc(.991, z, .301), arc(.009, z, .301)]
            near, far = stone(.227), stone(-.02)
            quad(m, CREAM if i % 2 else SAND, near if side < 0 else near[::-1])
            for j in (0, 2):
                rim = [near[j], far[j], far[j+1], near[j+1]]
                quad(m, SAND, rim if side < 0 else rim[::-1])
        mid = (left[0]+right[0])/2
        low = min(left[2], right[2])
        m.solid(f"vault_{i}", (mid, depth/2, (low+4.1)/2), (right[0]-left[0], depth, 4.1-low))
    m.box(BEAM, (0, depth/2, 5.214), (3.62, depth, 2.228))
    m.solid("loft", (0, depth/2, 5.214), (3.6, depth, 2.228))
    m.box(TAR, (0, depth/2, 6.398), (3.756, depth+.565, .14))
    for sign, y in ((-1, 0), (1, depth)):
        wall = Front(m, 6.3, y=y, outside=sign)
        wall.bar(IRON, -1.93, 1.93, 3.879, 4.06, .384, .125)
        for x in (-1.669, 1.669):
            wall.bar(OXIDE, x-.139, x+.139, spring, 4.1, .201, .027)
        for x in (-1.152, 0, 1.152):
            wall.sash(x, 4.973, .867, .992, CREAM, 3)


def stack(m):
    block(m, 3.55, 4.98, 3.05, quay)
    m.box(TAR, (0, 0, 3.145), (3.889, 5.197, .19))
    m.lathe(OXIDE, (0, 0, 3.24), [(1.266, 0), (1.266, .405), (1.027, .582),
                                   (.689, 10.77), (.816, 11.12), (.816, 11.5), (.568, 11.5),
                                   (.568, 10.75), (.01, 10.75)], 28)
    m.solid("chimney", (0, 0, 8.95), (1.56, 1.56, 11.72))
    m.disc(IRON, (0, 0, 14.587), .853, .09, sides=28)
    if m.near:
        m.disc(CREAM, (0, 0, 13.24), .744, .469, sides=28)
        for j in range(6):
            m.disc(IRON, (0, 0, 4.43+j*1.54), 1.042-.051*j, .088, sides=28)
        Front(m, 3.05, x=-1.775).hatch(.16, 2.138, .031, 2.584, STEEL)
    if m.fine:
        for x in (-.233, .233):
            m.rail(IRON, [(x, -1.348, 3.4), (x, -.922, 14.87)], .028)
        for i in range(32):
            m.box(ZINC, (0, -1.337+i*.0134, 3.69+i*.354), (.483, .032, .027))
