"""Sealed glazing and masonry share a collider. Pockets run between independent faces."""

from dataclasses import dataclass

from finishes import ASH, INK, MILK, SAND, TEAL, WHITE, ZINC, brick, tiles
from plan import HEAD, HEIGHT, LEAF


@dataclass(frozen=True)
class Opening:
    left: float
    right: float
    sill: float
    head: float
    panes: int = 0


def door(centre, width=LEAF, height=HEAD):
    return Opening(centre - width/2, centre + width/2, 0, height)


def window(centre, width, panes=2, sill=.78, head=2.61):
    return Opening(centre - width/2, centre + width/2, sill, head, panes)


class Wall:
    def __init__(self, model, minus, plus, *, x=None, y=None):
        self.m = model
        self.vertical = x is not None
        self.line = x if self.vertical else y
        self.finishes = {-1: minus, 1: plus}

    def shape(self, a, b, low, high, depth=.3, offset=0):
        u, v = (a + b)/2, self.line + offset
        w, d = b - a, depth
        if self.vertical:
            u, v, w, d = v, u, d, w
        return (u, v, (low + high)/2), (w, d, high - low)

    def bar(self, colour, *args):
        self.m.box(colour, *self.shape(*args))

    def face(self, side, paint, a, b, low, high):
        at, _ = self.shape(a, b, low, high, .3, .15*side)
        angle = side*90 if self.vertical else (90 + side*90)
        self.m.panel(paint, at, b-a, high-low, (0, 0, angle))
        if paint in (brick, tiles):
            u = a if (side > 0) == self.vertical else -b
            uv = self.m.parts[-1][1].uv0
            uv[:] = (uv * [b-a, high-low] + [u, -high]) / ([2, 1] if paint == brick else [.8, .8])

    def pier(self, a, b, low=0, high=HEIGHT):
        if b <= a:
            return
        for side, paint in self.finishes.items():
            if isinstance(paint, tuple) and self.m.near:
                bottom = low
                for top, colour in zip((.113, .974, 1.012, high), (paint[1], paint[0], ASH, MILK)):
                    if bottom < min(top, high):
                        self.face(side, colour, a, b, bottom, min(top, high))
                        bottom = min(top, high)
            else:
                self.face(side, paint[0] if isinstance(paint, tuple) else paint, a, b, low, high)

    def casing(self, a, b, head):
        """Keep the pocket clear even at full travel, including both handles."""
        if not self.m.near:
            for side in (-1, 1):
                at, _ = self.shape(a-.078, b+.078, head, head+.083, .3, side*.16)
                angle = side*90 if self.vertical else (90 + side*90)
                self.m.panel(MILK, at, b-a+.156, .083, (0, 0, angle))
            return
        for side in (-1, 1):
            offset = side*.168
            self.bar(MILK, a-.078, b+.078, head, head+.083, .036, offset)
            for x in (a-.039, b+.039):
                self.bar(WHITE, x-.039, x+.039, .012, head, .036, offset)
            if self.m.fine:
                self.bar(ASH, a-.094, b+.094, head+.083, head+.115, .055, side*.178)
            for jamb in (a, b):
                self.bar(INK, jamb-.021, jamb+.021, .012, head-.005, .068, side*.115)
        self.bar(INK, a, b, head, head+.025, .298)

    def frame(self, item):
        a, b, low, high = item.left, item.right, item.sill, item.head
        if not self.m.near:
            for side in (-1, 1):
                angle = side*90 if self.vertical else (90 + side*90)
                for x in (a+.044, b-.044):
                    at, _ = self.shape(x-.044, x+.044, low, high, .3, side*.15)
                    self.m.panel(MILK, at, .088, high-low, (0, 0, angle))
                for i in range(1, item.panes):
                    x = a+(b-a)*i/item.panes
                    at, _ = self.shape(x-.033, x+.033, low, high, .3, side*.077)
                    self.m.panel(WHITE, at, .066, high-low, (0, 0, angle))
                for z in (low, high-.083):
                    at, _ = self.shape(a+.088, b-.088, z, z+.083, .3, side*.15)
                    self.m.panel(MILK, at, b-a-.176, .083, (0, 0, angle))
            if high-low > 1:
                self.bar(MILK, a+.088, b-.088, high-.55, high-.49, .163)
            return
        for x in (a+.044, b-.044):
            self.bar(MILK, x-.044, x+.044, low, high, .302)
        for z in (low+.042, high-.042):
            self.bar(MILK, a+.088, b-.088, z-.042, z+.042, .299)
        for i in range(1, item.panes):
            x = a+(b-a)*i/item.panes
            self.bar(WHITE, x-.033, x+.033, low+.084, high-.084, .154)
        if high-low > 1:
            self.bar(MILK, a+.088, b-.088, high-.55, high-.49, .163)
        self.bar(ZINC, a-.072, b+.072, low-.06, low, .446)
        for side, outside in self.finishes.items():
            if outside != brick:
                continue
            self.bar(SAND, a-.128, b+.128, high, high+.127, .06, side*.18)
            if self.m.fine:
                self.bar(MILK, a-.162, b+.162, high+.127, high+.16, .081, side*.19)
                for x in (a-.026, b+.026):
                    self.bar(TEAL, x-.026, x+.026, low, high, .048, side*.174)

    def run(self, start, end, *openings):
        def solid(a, b, bottom=0):
            if a < b:
                self.m.solid(f"wall_{len(self.m.boxes)}", *self.shape(a, b, bottom, HEIGHT))

        edge = start
        for item in sorted(openings, key=lambda it: it.left):
            a, b = item.left, item.right
            assert start <= a < b <= end and 0 <= item.sill < item.head < HEIGHT
            self.pier(start, a)
            if item.sill:
                self.pier(a, b, 0, item.sill)
                self.frame(item)
            else:
                solid(edge, a)
                solid(a, b, item.head)
                edge = b
                self.casing(a, b, item.head)
            self.pier(a, b, item.head)
            start = b
        self.pier(start, end)
        solid(edge, end)
