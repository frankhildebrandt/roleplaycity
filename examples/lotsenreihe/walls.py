"""Build the two faces of a wall separately, leaving the full centre free for sliding leaves."""

from dataclasses import dataclass

import greenware as gw

from finishes import ASH, INK, LINEN, SLATE, WHITE

HALF = .13
FLOOR = .012


@dataclass(frozen=True)
class Opening:
    x: float
    width: float
    sill: float = 0
    head: float = 2.33
    panes: int = 2


def door(x):
    return Opening(x, 1.18)


def window(x, width, panes=2, sill=.76, head=2.54):
    return Opening(x, width, sill, head, panes)


def panel(m, paint, points, uv):
    m.put(paint, gw.mesh(points, [(0, 1, 2), (0, 2, 3)], uv0=uv))


class Wall:
    def __init__(self, m, height, *, x=None, y=None, outside=0, finish=None, inner=LINEN, modern=False):
        self.m, self.height = m, height
        self.vertical = x is not None
        self.offset = x if self.vertical else y
        self.outside, self.finish, self.inner = outside, finish, inner
        self.modern = modern

    def point(self, u, v, z):
        return (self.offset+v, u, z) if self.vertical else (u, self.offset+v, z)

    def shape(self, a, b, bottom, top, depth, offset=0):
        at = self.point((a+b)/2, offset, (bottom+top)/2)
        return at, (depth, b-a, top-bottom) if self.vertical else (b-a, depth, top-bottom)

    def bar(self, colour, *args):
        self.m.box(colour, *self.shape(*args))

    def face(self, side, a, b, bottom, top, *, trim=None):
        outside = side == self.outside
        paint = trim or (self.finish if outside else self.inner)
        offset = HALF+.014 if trim else HALF
        u, v = (.98, 3.2) if self.modern and outside else (3.2, 1.44)
        if side != (1 if self.vertical else -1):
            a, b = b, a
        coords = ((a, bottom), (b, bottom), (b, top), (a, top))
        panel(self.m, paint, [self.point(t, side*offset, z) for t, z in coords],
              [(t/u, -z/v) for t, z in coords])

    def section(self, a, b, bottom, top):
        if b <= a or top <= bottom:
            return
        self.m.solid(f"wall_{len(self.m.boxes)}", *self.shape(a, b, bottom, top, 2*HALF))
        for side in (-1, 1):
            self.face(side, a, b, bottom, top)
            if self.m.near and bottom == 0:
                outer = side == self.outside
                if outer and self.vertical and not self.has_windows:
                    continue
                self.face(side, a, b, FLOOR, .218 if outer else .094, trim=INK if outer else WHITE)

    def frame(self, o, a, b):
        """Sills block movement. The clear portions above them admit daylight and camera rays."""
        low, high = o.sill, o.head
        paint = INK if self.modern else WHITE
        for x in (a+.044, b-.044):
            self.bar(paint, x-.044, x+.044, low, high, .294)
        for z in (low+.042, high-.042):
            self.bar(paint, a+.088, b-.088, z-.042, z+.042, .29)
        for i in range(1, o.panes):
            x = a+(b-a)*i/o.panes
            self.bar(paint, x-.028, x+.028, low+.084, high-.084, .126)
        if not self.m.near:
            return
        self.bar(ASH if self.modern else WHITE, a-.073, b+.073, low-.058, low, .412)
        if not self.modern and high-low > 1:
            self.bar(paint, a+.088, b-.088, high-.578, high-.536, .115)
            self.bar(WHITE, a-.074, b+.074, high, high+.085, .332)
        if self.m.fine:
            for x in (a-.028, b+.028):
                self.bar(paint, x-.028, x+.028, low, high, .044, self.outside*.152)
            self.bar(SLATE, a-.043, b+.043, low-.082, low-.058, .326)

    def casing(self, a, b, high):
        paint = INK if self.modern else WHITE
        for side in (-1, 1):
            self.bar(paint, a-.092, b+.092, high, high+.087, .054, side*.157)
            for x in (a-.046, b+.046):
                self.bar(paint, x-.046, x+.046, FLOOR, high, .054, side*.157)
            if self.m.fine:
                self.bar(ASH, a-.102, b+.102, high+.056, high+.084, .026, side*.197)
        width, depth = (2*HALF, b-a) if self.vertical else (b-a, 2*HALF)
        self.m.panel(SLATE, self.point((a+b)/2, 0, high), width, depth, (90, 0, 0))
        if self.outside:
            self.cap(a, 1, high, INK)
            self.cap(b, -1, high, INK)
            self.bar(SLATE, a, b, 0, .016, .26)

    def cap(self, edge, side, height, paint):
        turn = (0, 0, 90*side if not self.vertical else 90+90*side)
        self.m.panel(paint, self.point(edge, 0, height/2), 2*HALF, height, turn)

    def run(self, start, end, *openings, cap=0):
        self.has_windows = any(o.sill for o in openings)
        if cap:
            self.cap(end if cap > 0 else start, cap, self.height, self.inner)
        for opening in sorted(openings, key=lambda o: o.x):
            a, b = opening.x-opening.width/2, opening.x+opening.width/2
            assert start <= a < b <= end and 0 <= opening.sill < opening.head <= self.height
            self.section(start, a, 0, self.height)
            self.section(a, b, 0, opening.sill)
            self.section(a, b, opening.head, self.height)
            if opening.sill:
                self.frame(opening, a, b)
            else:
                self.casing(a, b, opening.head)
            start = b
        self.section(start, end, 0, self.height)
