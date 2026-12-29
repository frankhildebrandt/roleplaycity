"""The wood oven has a clipped ceramic dome so its firebox is open into the room."""

from math import cos, pi, sin

import greenware as gw

from examples.glow import lamp
from palette import (BRASS, BRICK, BUTTER, CLAY, COFFEE, CREAM, GOLD, HONEY, INK,
                     IRON, OAK, PEEL, PINE, STONE, TOMATO, WINE)


def dome(m):
    """Flatten the fronts of the lower rings behind the arch of the firebox."""
    n = (36, 20, 12)[m.lod]
    rings = [(1.025, 1.075), (1.025, 1.35), (.946, 1.65), (.807, 1.86),
             (.624, 2.013), (.431, 2.117), (.305, 2.166)]
    for i, (low, high) in enumerate(zip(rings, rings[1:])):
        points = []
        for r, h in (low, high):
            for j in range(n+1):
                u = 2*pi*j/n
                points.append((r*sin(u), max(-.533, .048-r*cos(u)), h))
        indices = []
        for j in range(n):
            indices.extend(((j, j+1, j+n+1), (j+1, j+n+2, j+n+1)))
        m.put((CLAY, TOMATO, CLAY, WINE, CLAY, BRICK)[i], gw.mesh(points, indices, crease_deg=55))
        if m.fine and i in (0, 1, 3):
            m.rail(GOLD, points[n+1:], .014, sides=6)
    m.disc(IRON, (0, .048, 2.22), .366, .18)
    m.disc(INK, (0, .048, 3.03), .221, 1.45)
    if m.near:
        for h in (2.34, 3.28):
            m.disc(BRASS, (0, .048, h), .262, .044)


def arch(m):
    def point(angle, r):
        return r*cos(angle), 1.155+.791*r*sin(angle)

    n = (15, 11, 7)[m.lod]
    for i in range(n):
        low, high = i*pi/n, (i+1)*pi/n
        outline = [point(low, .539), point(low, .748), point(high, .748), point(high, .539)]
        paint = (CREAM, GOLD, STONE)[i % 3]
        m.put(paint, gw.loft([outline], .548, axis="-y", at=(0, -.54, 0)))
    for s in (-1, 1):
        m.box(CREAM, (s*.645, -.814, 1.109), (.211, .548, .092))
    back = [point(i*pi/n, .556) for i in range(n+1)]
    m.put(INK, gw.loft([back+[(-.556, 1.082), (.556, 1.082)]], .042, axis="-y", at=(0, -.535, 0)))
    m.box(IRON, (0, -.791, 1.092), (1.115, .487, .058))
    if m.near:
        m.box(BRICK, (0, -1.103, 1.687), (.146, .056, .253), .014)
        m.disc(GOLD, (0, -1.143, 1.692), .042, .045, "+y", 12)


def fire(m):
    m.oval(lamp(TOMATO), (0, -.729, 1.139), (.494, .148, .048))
    for i, h in enumerate((.17, .30, .208, .409, .293, .38, .21, .27, .142)):
        x = (i-4)*.101
        for paint, s, y in ((PEEL, 1, -.638), (BUTTER, .6, -.711)):
            edge = .061*s
            outline = [(-edge, 0), (edge, 0), (edge*.91, h*s*.42),
                       (-edge*.83, h*s), (-edge*.61, h*s*.55)]
            m.put(lamp(paint), gw.loft([outline], .055, axis="-y", at=(x, y, 1.142)))
    for x in (-.23, .153):
        m.box(COFFEE, (x, -.817, 1.173), (.48, .102, .073), .015, turn=(0, 6, 8))
        if m.near:
            for j in (-1, 0, 1):
                m.box(lamp(TOMATO), (x+.136*j, -.876, 1.178), (.064, .028, .016), .004)


def oven(m):
    m.solid("hearth", (0, -.068, 1.114), (2.196, 2.198, 2.228))
    m.box(PINE, (0, .25, .48), (2.096, 1.64, .96), .016)
    for x in (-.843, .843):
        m.box(BRICK, (x, -.798, .482), (.45, .52, .962), .015)
    m.box(INK, (0, -.574, .473), (1.24, .038, .901))
    m.box(STONE, (0, -.833, .10), (1.24, .526, .20))
    m.box(BRASS, (0, -.057, .915), (2.172, 2.272, .067))
    m.box(CREAM, (0, -.039, 1.006), (2.21, 2.272, .145), .033)
    if m.near:
        for j, count in enumerate((6, 5, 6, 5)):
            for i in range(count):
                x, z = (i-(count-1)/2)*.191, .294+j*.168
                y = -.83-.017*sin(i*8+j)
                m.disc(COFFEE, (x, y, z), .093, .454, "+y", 10)
                m.disc(HONEY if i % 2 else OAK, (x, y-.229, z), .074, .008, "+y", 10)
                if m.fine:
                    m.disc(STONE, (x+.012, y-.236, z), .027, .011, "+y", 8)
    dome(m)
    arch(m)
    fire(m)


def peel(m):
    """Rest the paddle blade on the floor, with its handle hanging from the brass hook."""
    m.disc(CREAM, (0, 0, .225), .225, .03, "+y", 28)
    m.disc(OAK, (0, 0, 1.024), .027, 1.382)
    if m.near:
        m.box(HONEY, (0, 0, .401), (.134, .045, .117), .01)
        m.disc(BRASS, (0, 0, 1.622), .032, .046)
        m.disc(BRASS, (0, .008, 1.804), .017, .103, "+y", 12)
        m.rail(COFFEE, [(0, .002, 1.696), (.059, 0, 1.786), (0, 0, 1.831),
                        (-.059, 0, 1.786), (0, .002, 1.696)], .008)
