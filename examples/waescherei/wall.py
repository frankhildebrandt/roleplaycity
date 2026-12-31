"""Open lights, solid sills and 18 cm cavities for the sliding panels."""

from typing import NamedTuple

import greenware as gw

from examples.cladding import open_box
from paint import BRASS, INK, IVORY, OAK, TEAL, clinker

HEIGHT = 3.55
HEAD = 2.37


class Opening(NamedTuple):
    left: float
    right: float
    sill: float
    top: float
    panes: int = 2


def door(x):
    return Opening(x - .64, x + .64, 0, HEAD)


def brickwork(m, points, axis, reverse=False):
    """Align the coursing on every pier, under the eaves and on both gables."""
    uv = [(p[axis] / 1.6, -p[2] / 1.6) for p in points]
    faces = [(0, i, i + 1) for i in range(1, len(points) - 1)]
    if reverse:
        faces = [(a, c, b) for a, b, c in faces]
    m.put(clinker, gw.mesh(points, faces, uv0=uv))


class Wall:
    """One cut list controls the render mesh and its collision boxes on both axes."""

    def __init__(self, m, line, *, side=False, exterior=0, colour=IVORY):
        self.m, self.line, self.side = m, line, side
        self.exterior, self.colour = exterior, colour
        self.half = .16 if exterior else .12

    def xyz(self, x, y, z):
        return (y, x, z) if self.side else (x, y, z)

    def bar(self, colour, u, v, z, w, d, h):
        self.m.box(colour, self.xyz(u, self.line + v, z), self.xyz(w, d, h))

    def face(self, side):
        return ("+" if side == 1 else "-") + ("x" if self.side else "y")

    def panel(self, a, b, low=0, high=HEIGHT, pocket=False):
        """Leave the top of each exterior parapet to the sill wherever its trim is visible."""
        w, h, k = b - a, high - low, self.half
        x, z = (a + b) / 2, (low + high) / 2
        at, size = self.xyz(x, self.line, z), self.xyz(w, 2 * k, h)
        self.m.solid(f"wall_{len(self.m.boxes)}", at, size)
        if pocket:
            for s in (-1, 1):
                self.bar(self.colour, x, s * (k - .015), z, w, .03, h)
        elif self.exterior:
            s = self.exterior
            openings = [self.face(s)]
            if high < HEIGHT and self.m.near:
                openings.append("+z")
            self.m.put(self.colour, open_box(size, *openings, at=at))
            pts = [(a, low), (b, low), (b, high), (a, high)]
            brickwork(self.m, [self.xyz(u, self.line + k * s, v) for u, v in pts],
                      int(self.side), reverse=(s > 0) != self.side)
        else:
            self.m.box(self.colour, at, size)
        if low == 0 and self.m.near:
            for s in (-1, 1):
                self.bar(INK, x, s * (k + .011), .086, w, .022, .14)

    def sill(self, mid, width, level):
        """The wall cap carries the oak finish. Butt the two overhangs against its edges."""
        if not self.exterior:
            self.bar(OAK, mid, 0, level - .041, width + .16, 2 * self.half + .15, .082)
            return
        x, y, _ = self.xyz(width, 2 * self.half, 0)
        self.m.panel(OAK, self.xyz(mid, self.line, level), x, y, (-90, 0, 0))
        for side in (-1, 1):
            stone = self.m.fine and side == self.exterior
            w, d, h = (width + .29, .118, .13) if stone else (width + .16, .075, .082)
            at = self.xyz(mid, self.line + side * (self.half + d/2), level - h/2)
            lip = open_box(self.xyz(w, d, h), self.face(-side), at=at)
            self.m.put(IVORY if stone else OAK, lip)

    def trim(self, hole):
        a, b, low, top, count = hole
        mid, w, k = (a + b) / 2, b - a, self.half
        if not low:
            for s in (-1, 1):
                for x in (a - .045, b + .045):
                    self.bar(TEAL, x, s * (k + .026), top / 2, .09, .052, top)
                self.bar(TEAL, mid, s * (k + .026), top + .046, w + .18, .052, .092)
                if self.m.fine:
                    self.bar(BRASS, mid, s * (k + .06), top + .085, w + .22, .022, .022)
            return
        for x in (a + .051, b - .051):
            self.bar(TEAL, x, 0, (top + low) / 2, .102, .185, top - low)
        for z in (low + .05, top - .05):
            self.bar(TEAL, mid, 0, z, w - .204, .18, .10)
        if self.m.near:
            for i in range(1, count):
                self.bar(TEAL, a + w * i / count, 0, (low + top) / 2, .055, .11, top - low - .2)
            if top - low > 1.45:
                self.bar(TEAL, mid, .01, top - .52, w - .204, .122, .06)
            self.sill(mid, w, low)
        if self.m.fine and self.exterior:
            s = self.exterior
            for x in (a - .048, b + .048):
                self.bar(IVORY, x, s * .192, (top + low) / 2, .096, .064, top - low)
            self.bar(IVORY, mid, s * .21, top + .065, w + .28, .10, .13)

    def run(self, start, end, *holes):
        pocket = not self.exterior and any(not o.sill for o in holes)
        for hole in holes:
            assert start < hole.left < hole.right < end and 0 <= hole.sill < hole.top < HEIGHT
            self.panel(start, hole.left, pocket=pocket)
            if hole.sill:
                self.panel(hole.left, hole.right, high=hole.sill)
            self.panel(hole.left, hole.right, low=hole.top)
            self.trim(hole)
            start = hole.right
        self.panel(start, end, pocket=pocket)
