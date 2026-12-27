"""The centre line of a 30 cm partition carries the leaf and its two shallow wall skins."""

from dataclasses import dataclass

from finishes import ASH, HONEY, INK, SHELL, SLATE, WHITE

HEIGHT = 3.48
VIDEO = 5.18


@dataclass(frozen=True)
class Opening:
    left: float
    right: float
    sill: float
    head: float
    lights: int = 1


def door(centre):
    return Opening(centre - .66, centre + .66, 0, 2.44)


class Wall:
    def __init__(self, m, *, x=None, y=None, paint=SHELL, height=HEIGHT):
        self.m = m
        self.vertical = x is not None
        self.offset = x if self.vertical else y
        self.paint, self.height = paint, height

    def shape(self, a, b, low, high, depth=.3, offset=0):
        u, v = (a+b)/2, self.offset+offset
        w, d = b-a, depth
        if self.vertical:
            u, v, w, d = v, u, d, w
        return (u, v, (low+high)/2), (w, d, high-low)

    def bar(self, colour, *args):
        at, size = self.shape(*args)
        self.m.box(colour, at, size)

    def section(self, a, b, low, high, skins=False):
        if b <= a or high <= low:
            return
        at, size = self.shape(a, b, low, high)
        self.m.solid(f"wall_{len(self.m.boxes)}", at, size)
        if skins:
            for side in (-1, 1):
                self.bar(self.paint, a, b, low, high, .04, .13*side)
        else:
            self.m.box(self.paint, at, size)

    def skirting(self, a, b):
        if not self.m.near:
            return
        for side in (-1, 1):
            at, _ = self.shape(a, b, .012, .094, offset=.155*side)
            angle = side*90 if self.vertical else (90+90*side)
            self.m.panel(SLATE, at, b-a, .082, (0, 0, angle))

    def casing(self, a, b, head):
        """Trim each skin separately so nothing crosses the path of a retracting leaf."""
        for side in (-1, 1):
            v = side*.168
            self.bar(INK, a-.082, b+.082, head, head+.081, .036, v)
            for x in (a-.041, b+.041):
                self.bar(ASH, x-.041, x+.041, .012, head, .036, v)
            if self.m.fine:
                self.bar(HONEY, a-.02, b+.02, head+.027, head+.053, .012, side*.192)

    def frame(self, opening):
        """A low masonry sill stops players while leaving the sightline and daylight unobstructed."""
        a, b = opening.left, opening.right
        low, high = opening.sill, opening.head
        for x in (a+.044, b-.044):
            self.bar(INK, x-.044, x+.044, low, high, .224)
        for z in (low+.042, high-.042):
            self.bar(INK, a+.088, b-.088, z-.042, z+.042, .22)
        for i in range(1, opening.lights):
            x = a+(b-a)*i/opening.lights
            self.bar(SLATE, x-.027, x+.027, low+.084, high-.084, .124)
        if self.m.near:
            self.bar(ASH, a-.067, b+.067, low-.058, low+.007, .398)
            if high - low > 2.1:
                self.bar(SLATE, a+.088, b-.088, high-.58, high-.526, .126)
        if self.m.fine:
            for side in (-1, 1):
                self.bar(WHITE, a+.09, b-.09, high-.101, high-.084, .017, side*.093)
                self.bar(HONEY, a-.024, b+.024, low-.045, low-.024, .012, side*.205)

    def run(self, start, end, *openings):
        pockets = any(o.sill == 0 for o in openings)
        trim = start
        if pockets:
            for a in (start, end-.036):
                self.bar(self.paint, a, a+.036, 0, self.height, .22)
        for opening in openings:
            a, b = opening.left, opening.right
            assert start <= a < b <= end and 0 <= opening.sill < opening.head <= self.height
            self.section(start, a, 0, self.height, pockets)
            self.section(a, b, 0, opening.sill)
            self.section(a, b, opening.head, self.height)
            if opening.sill:
                self.frame(opening)
            elif self.m.near:
                self.skirting(trim, a)
                trim = b
                self.casing(a, b, opening.head)
            start = b
        self.section(start, end, 0, self.height, pockets)
        self.skirting(trim, end)
