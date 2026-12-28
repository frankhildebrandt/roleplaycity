"""Layered masonry with real openings. X runs along the street, Y inland, Z upwards."""

from dataclasses import dataclass

import greenware as gw

from examples.cladding import open_box
from surfaces import BEAM, BRASS, CREAM, GLASS, IRON, LIME, MOSS, OAK, PETROL, SAND, STEEL, TAR, ZINC

FLOOR = .024


@dataclass(frozen=True)
class Opening:
    centre: float
    width: float = 1.24
    sill: float = 0
    head: float = 2.36
    divisions: int = 2


def window(centre, width=1.48, sill=.89, head=2.58, divisions=2):
    return Opening(centre, width, sill, head, divisions)


def carpet(m, paint, left, right, start, end, top=FLOOR, repeat=(3.2, 1.6)):
    points = [(left, start, top), (right, start, top), (right, end, top), (left, end, top)]
    u, v = repeat
    m.put(paint, gw.mesh(points, [(0, 1, 2), (0, 2, 3)], uv0=[(x/u, -y/v) for x, y, _ in points]))


class Wall:
    """Map all wall details from running metres and signed distance to the centre line."""

    def __init__(self, m, height, *, x=None, y=None, outside=-1, skin=None, paint=LIME):
        self.m, self.height, self.paint = m, height, paint
        self.along_y = x is not None
        self.offset = x if self.along_y else y
        self.sign, self.skin = outside, skin

    def shape(self, a, b, low, high, depth=.3, distance=0):
        u, v = (a+b)/2, self.offset+distance*self.sign
        w, d = b-a, depth
        if self.along_y:
            u, v, w, d = v, u, d, w
        return (u, v, (low+high)/2), (w, d, high-low)

    def bar(self, paint, *args):
        self.m.box(paint, *self.shape(*args))

    def face(self, paint, a, b, low, high, distance):
        at, _ = self.shape(a, b, low, high, distance=distance)
        side = self.sign if distance >= 0 else -self.sign
        angle = 90*side if self.along_y else 90*(1+side)
        self.m.panel(paint, at, b-a, high-low, (0, 0, angle), ((b-a)/4, (high-low)/3))
        part = self.m.parts[-1][1]
        part.uv0[:] += [(-b if angle in (-90, 180) else a)/4, -high/3]

    def section(self, a, b, low, high, pocket=False):
        if b <= a or high <= low:
            return
        if not self.m.near:
            if self.skin:
                self.face(self.skin, a, b, low, high, .15)
            return
        at, size = self.shape(a, b, low, high)
        self.m.solid(f"wall_{len(self.m.boxes)}", at, size)
        if pocket:
            for side in (-1, 1):
                self.bar(self.paint, a, b, low, high, .04, .13*side)
        elif self.skin:
            front = ("+" if self.sign > 0 else "-") + ("x" if self.along_y else "y")
            self.m.put(self.paint, open_box(size, front, at=at))
            self.face(self.skin, a, b, low, high, .15)
        else:
            self.m.box(self.paint, at, size)

    def trim(self, a, b):
        if b <= a or not self.m.near:
            return
        if self.skin:
            self.bar(STEEL, a, b, .018, .35, .064, .182)
            self.bar(SAND, a, b, .35, .42, .096, .198)
        else:
            self.face(BEAM, a, b, FLOOR, .14, .168)
        self.face(BEAM, a, b, FLOOR, .14, -.168)

    def frame(self, a, b, sill, head, lights):
        """Return the recess to both faces. Keep the centre of each pane physically clear."""
        if not self.m.near:
            self.face(GLASS, a, b, sill, head, .15)
            return
        frame = PETROL if self.skin else MOSS
        for pos in (a, b-.085):
            self.bar(frame, pos, pos+.085, sill, head, .19)
        for pos in (sill, head-.082):
            self.bar(frame, a+.085, b-.085, pos, pos+.082, .18)
        for i in range(1, lights):
            mid = a+(b-a)*i/lights
            self.bar(CREAM, mid-.029, mid+.029, sill+.082, head-.082, .117)
        self.bar(CREAM, a+.085, b-.085, head-.53, head-.476, .123)
        self.bar(SAND, a-.095, b+.095, sill-.065, sill+.006, .45, .012)
        self.bar(OAK, a-.105, b+.105, head, head+.12, .09, .195)
        if self.m.fine:
            self.bar(CREAM, a-.07, b+.07, head+.12, head+.154, .095, .198)
            self.bar(ZINC, a-.065, b+.065, sill-.062, sill-.029, .019, .242)
            for x in (a-.045, b+.045):
                self.bar(CREAM, x-.045, x+.045, sill+.006, head, .048, .174)

    def casing(self, a, b, head):
        if not self.m.near:
            self.face(PETROL, a, b, 0, head, .15)
            return
        for side in (-1, 1):
            self.bar(IRON, a-.105, b+.105, head, head+.103, .066, .183*side)
            for x in (a-.056, b+.056):
                self.bar(OAK if side < 0 else PETROL, x-.048, x+.048, FLOOR+.005, head, .056, .178*side)
            if self.m.fine:
                self.bar(BRASS, a-.073, b+.073, head+.041, head+.064, .014, .218*side)
        if self.skin:
            self.bar(TAR, a, b, .016, FLOOR, .3)

    def run(self, start, end, *openings):
        if not self.skin and not self.m.near:
            return
        if self.along_y and not self.m.near:
            start, end = start-.3, end+.3
        pockets = not self.skin and any(o.sill == 0 for o in openings)
        trim = start
        for opening in openings:
            a = opening.centre-opening.width/2
            b = opening.centre+opening.width/2
            assert start <= a < b <= end and 0 <= opening.sill < opening.head <= self.height
            self.section(start, a, 0, self.height, pockets)
            self.section(a, b, 0, opening.sill)
            self.section(a, b, opening.head, self.height)
            if opening.sill:
                self.frame(a, b, opening.sill, opening.head, opening.divisions)
            else:
                self.trim(trim, a-.108)
                self.casing(a, b, opening.head)
                trim = b+.108
            start = b
        self.section(start, end, 0, self.height, pockets)
        self.trim(trim, end)
