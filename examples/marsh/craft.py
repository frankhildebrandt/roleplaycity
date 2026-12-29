"""Timber and ironwork. Dimensions in metres, +Y inland, +Z up."""

from math import atan2, cos, degrees, hypot, sin, tau

import greenware as gw

from masonry import Wall, carpet
from surfaces import BEAM, BRASS, CREAM, IRON, OAK, PETROL, boards


def block(m, paint, at, size, bevel=0):
    m.box(paint, at, size, bevel)
    m.solid(f"body_{len(m.boxes)}", at, size)


def brace(m, paint, a, b, y, width=.12, depth=.08):
    """Rectangular timber joining two points in the XZ plane."""
    x0, z0 = a
    x1, z1 = b
    axis = degrees(atan2(z1-z0, x1-x0))
    m.box(paint, ((x0+x1)/2, y, (z0+z1)/2), (hypot(x1-x0, z1-z0), depth, width),
          turn=(0, -axis, 0))


def wheel(m, x, y, z, radius, colour, spokes=6):
    n = (32, 16, 10)[m.lod]
    rim = [(x+radius*cos(i*tau/n), y, z+radius*sin(i*tau/n)) for i in range(n+1)]
    m.rail(colour, rim, radius*.085, sides=8)
    m.disc(IRON, (x, y, z), radius*.18, radius*.31, "+y", 16)
    for i in range(spokes//2):
        a = i * tau / spokes
        m.box(colour, (x, y, z), (1.97*radius, radius*.094, radius*.105),
              turn=(0, a*360/tau, 0))
    if m.fine:
        m.disc(BRASS, (x, y-radius*.16, z), radius*.084, .054, "+y", 12)


def sheet(m, paint, points):
    """Thin metal and cloth are visible from either side."""
    faces = [(0, i, i+1) for i in range(1, len(points)-1)]
    m.put(paint, gw.mesh(points, faces))
    m.put(paint, gw.mesh(points, [f[::-1] for f in faces]))


class FarmWall(Wall):
    """Keep the big open portals visible at every distance."""

    def casing(self, a, b, head):
        self.bar(BEAM, a-.15, b+.15, head, head+.16, .37)
        for side in (a-.085, b+.085):
            self.bar(OAK, side-.074, side+.074, 0, head, .36)
            if self.m.near:
                self.bar(CREAM, side-.075, side+.075, .32, head+.14, .046, .194)


def shell(m, half, depth, height, paint, front, sides, back, floor=boards):
    carpet(m, floor, -half+.28, half-.28, .28, depth-.28)
    FarmWall(m, height, y=.15, skin=paint).run(-half, half, *front)
    FarmWall(m, height, y=depth-.15, skin=paint, outside=1).run(-half, half, *back)
    for sign, windows in zip((-1, 1), sides):
        FarmWall(m, height, x=(half-.15)*sign, skin=paint, outside=sign).run(.3, depth-.3, *windows)
    block(m, BEAM, (0, depth/2, height+.065), (2*half, depth, .13))
    if m.near:
        for i in range(1, 5):
            m.box(OAK, (0, i*depth/5, height-.105), (half*2-.6, .16, .21))
        for x in (-half+.06, half-.06):
            m.box(PETROL, (x, -.077, height/2), (.14, .15, height))
