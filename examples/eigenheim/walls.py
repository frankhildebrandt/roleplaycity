"""Wall sections in shop coordinates: X across the street, Y towards the garden, Z up."""

from dataclasses import dataclass, replace

import greenware as gw
import numpy as np

from examples.restaurant.model import take_face
from finishes import CHALK, FOG, GREEN, HONEY, INK, LINEN, OAK, ONYX, SAND, WALNUT, brick

COTTAGE, VILLA = 2.92, 3.26
FLOOR = .012


def paving(m, finish, x0, x1, y0, y1, repeat, z=FLOOR):
    points = [(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)]
    uv = [(x/repeat[0], -y/repeat[1]) for x, y, _ in points]
    m.put(finish, gw.mesh(points, [(0, 1, 2), (0, 2, 3)], uv0=uv))


@dataclass(frozen=True)
class Opening:
    left: float
    right: float
    sill: float
    head: float
    panes: int = 1


def door(centre, width=1.20, head=2.32):
    return Opening(centre-width/2, centre+width/2, 0, head)


class Wall:
    """Cut the same openings in the wall and in its collision volumes."""

    def __init__(self, m, height, *, x=None, y=None, outside=0, paint=LINEN):
        self.m, self.height = m, height
        self.vertical = x is not None
        self.offset = x if self.vertical else y
        self.outside, self.paint = outside, paint
        self.cottage = height == COTTAGE
        self.half = .15 if outside else .12

    def shape(self, a, b, low, high, depth, offset=0):
        u, v = (a+b)/2, self.offset+offset
        w, d = b-a, depth
        if self.vertical:
            u, v, w, d = v, u, d, w
        return (u, v, (low+high)/2), (w, d, high-low)

    def bar(self, colour, *args):
        return self.m.box(colour, *self.shape(*args))

    def section(self, a, b, low, high, pocket=False):
        if b <= a or low >= high:
            return
        at, size = self.shape(a, b, low, high, 2*self.half)
        self.m.solid(f"wall_{len(self.m.boxes)}", at, size)
        if pocket:
            for side in (-1, 1):
                self.bar(self.paint, a, b, low, high, .032, side*(self.half-.016))
            return
        block = self.m.box(self.paint, at, size)
        if self.cottage and self.outside:
            axis = 0 if self.vertical else 1
            face = take_face(block, axis, self.outside)
            uv = np.column_stack((block.positions[:, 1-axis]/2, -block.positions[:, 2]/1.24))
            self.m.parts.append((brick, replace(block, indices=face, uv0=uv)))

    def frame(self, o):
        a, b, low, high = o.left, o.right, o.sill, o.head
        paint, trim = (CHALK, GREEN) if self.cottage else (INK, WALNUT)
        for x in (a, b-.069):
            self.bar(paint, x, x+.069, low, high, .188)
        for z in (low, high-.065):
            self.bar(paint, a+.069, b-.069, z, z+.065, .18)
        for i in range(1, o.panes):
            x = a+(b-a)*i/o.panes
            self.bar(paint, x-.029, x+.029, low+.065, high-.065, .131)
        if not self.m.near:
            return
        self.bar(trim, a-.042, b+.042, low-.051, low+.002, .394)
        transom = high-(.48 if self.cottage else .41)
        if high-low > 1.18:
            self.bar(paint, a+.069, b-.069, transom-.018, transom+.018, .078)
        if self.m.fine and self.cottage and high-low > 1.18:
            for i in range(o.panes):
                x = a + (b-a)*(i+.5)/o.panes
                self.bar(FOG, x-.012, x+.012, low+.065, high-.065, .046)
            self.bar(FOG, a+.069, b-.069, low+.495, low+.519, .048)
            self.bar(CHALK, a-.066, b+.066, high, high+.062, .046, self.outside*.173)

    def casing(self, a, b, head):
        timber, lintel = (CHALK, GREEN) if self.cottage else (OAK, ONYX)
        for side in (-1, 1):
            v = side*(self.half+.018)
            for x in (a-.054, b):
                self.bar(timber, x, x+.054, FLOOR, head, .036, v)
            self.bar(lintel, a-.058, b+.058, head, head+.088, .036, v)
            if self.m.fine:
                self.bar(HONEY, a-.037, b+.037, head+.029, head+.047, .012, v+side*.027)

    def plinth(self, a, b):
        if not self.m.near or a >= b:
            return
        for side in (-1, 1):
            if side == self.outside:
                paint, top = (INK, .235) if self.cottage else (SAND, .11)
            else:
                paint, top = (CHALK, .115) if self.cottage else (WALNUT, .074)
            at, _ = self.shape(a, b, FLOOR, top, .016, side*(self.half+.008))
            angle = side*90 if self.vertical else 90+90*side
            self.m.panel(paint, at, b-a, top-FLOOR, (0, 0, angle))

    def run(self, start, end, *openings):
        pocket = not self.outside and any(o.sill == 0 for o in openings)
        trim = start
        for o in openings:
            a, b = o.left, o.right
            assert start <= a < b <= end and 0 <= o.sill < o.head <= self.height
            self.section(start, a, 0, self.height, pocket)
            self.section(a, b, 0, o.sill)
            self.section(a, b, o.head, self.height)
            if o.sill:
                self.frame(o)
            else:
                self.plinth(trim, a-.054)
                trim = b+.054
                if self.m.near:
                    self.casing(a, b, o.head)
                if self.outside:
                    self.bar(INK, a, b, 0, .018, .30)
            start = b
        self.section(start, end, 0, self.height, pocket)
        self.plinth(trim, end)
