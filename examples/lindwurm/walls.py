"""Straight wall runs with openings. Every visible piece also becomes a collision box."""

from math import cos, hypot, radians, sin

import greenware as gw

THICK = .3


class Run:
    """One outer wall, measured from left to right as seen from the pavement."""

    def __init__(self, m, name, start, yaw, length):
        self.m, self.name, self.start, self.yaw, self.length = m, name, start, yaw, length

    def point(self, u, depth):
        a = radians(self.yaw)
        x, y = self.start
        return x+u*cos(a)-depth*sin(a), y+u*sin(a)+depth*cos(a)

    def box(self, paint, left, right, low, high, front=0, back=THICK, bevel=0):
        """A visible box. Negative depths stand proud of the facade."""
        x, y = self.point((left+right)/2, (front+back)/2)
        size = right-left, back-front, high-low
        self.m.box(paint, (x, y, (low+high)/2), size, bevel, (0, 0, self.yaw))

    def solid(self, left, right, low, high):
        if self.m.fine:
            x, y = self.point((left+right)/2, THICK/2)
            shape = gw.box(right-left, THICK, high-low, at=(x, y, (low+high)/2), turn=(0, 0, self.yaw))
            self.m.boxes[f"{self.name}_{len(self.m.boxes)}"] = gw.draw(shape)

    def piece(self, outside, inside, left, right, low, high):
        self.box(outside, left, right, low, high, 0, .17)
        self.box(inside, left, right, low, high, .17, THICK)
        self.solid(left, right, low, high)

    def wall(self, outside, inside, openings, height):
        """Each opening is (left, right, sill, head). A sill of zero makes a doorway."""
        edge = 0
        for left, right, sill, head in openings:
            self.piece(outside, inside, edge, left, 0, height)
            if sill:
                self.piece(outside, inside, left, right, 0, sill)
            self.piece(outside, inside, left, right, head, height)
            edge = right
        self.piece(outside, inside, edge, self.length, 0, height)


def between(m, name, a, b):
    """A run from one corner to the next, with its outside on the right-hand side of the path."""
    from math import atan2, degrees
    dx, dy = b[0]-a[0], b[1]-a[1]
    return Run(m, name, a, degrees(atan2(dy, dx)), hypot(dx, dy))


def polygon(m, paint, points, z, scale, up=True):
    """A flat convex floor or ceiling. The print repeats every `scale` metres."""
    corners = [(x, y, z) for x, y in points]
    faces = [(0, i, i+1) if up else (0, i+1, i) for i in range(1, len(points)-1)]
    m.put(paint, gw.mesh(corners, faces, uv0=[(x/scale, -y/scale) for x, y in points]))


def inset(points, distance):
    """Move every side of a counterclockwise convex outline inwards."""
    lines = []
    for (x, y), (u, v) in zip(points, points[1:]+points[:1]):
        length = hypot(u-x, v-y)
        nx, ny = -(v-y)/length, (u-x)/length
        lines.append((x+nx*distance, y+ny*distance, u-x, v-y))
    result = []
    for a, b in zip(lines[-1:]+lines[:-1], lines):
        cross = a[2]*b[3]-a[3]*b[2]
        t = ((b[0]-a[0])*b[3]-(b[1]-a[1])*b[2])/cross
        result.append((a[0]+a[2]*t, a[1]+a[3]*t))
    return result


def skirt(m, paint, lower, upper, low, high):
    """Join two outlines with one sloping face per side."""
    for i in range(len(lower)):
        j = (i+1) % len(lower)
        points = [(*lower[i], low), (*lower[j], low), (*upper[j], high), (*upper[i], high)]
        m.put(paint, gw.mesh(points, [(0, 1, 2), (0, 2, 3)]))
