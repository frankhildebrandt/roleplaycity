"""Pattern pieces measured down from the shoulder joint in millimetres."""

import numpy as np

from coats.notions import Panel
from dresses.details import bow
from revier.gowns import petal
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


class BodicePanel(Panel):
    def darts(self, top, waist, spread, width=5):
        """Curve paired princess seams towards the belt."""
        t = np.linspace(0, 1, 21)
        x = spread + (103 - spread) * (1 - t) + 10 * np.sin(2 * np.pi * t)
        for side in (-1, 1):
            self.tape(np.column_stack((x * side, top + (waist - top) * t)), width, STITCH)

    def tabs(self, x, top, bottom, count):
        """Bridge two rows of shank buttons with horizontal frogs."""
        for y in np.linspace(top, bottom, count):
            self.tape([(-x, y), (0, y + 6), (x, y)], 9)
            for side in (-1, 1):
                self.stud(side * x, y, 5, 10)

    def chevron(self, top, point, width, role=BAND):
        self.tape([(-106, top), (0, point), (106, top)], width, role)

    def bib(self, top, bottom, span, gap=0):
        """Return each laced panel separately so its underside follows the local curvature."""
        y = np.linspace(top, bottom, 13)
        x = span * np.interp(y, [top, bottom - 25, bottom], [1, .84, .39])
        left, right = (np.column_stack((side * x, y)) for side in (-1, 1))
        if gap:
            seam = np.full_like(y, gap / 2)
            self.patch(left, np.column_stack((-seam, y)), BAND, 5, 5)
            self.patch(np.column_stack((seam, y)), right, BAND, 5, 5)
        else:
            self.patch(left, right, BAND, 5, 9)
        for edge in (left, right):
            self.tape(edge, 5, STITCH, 9)

    def lace_up(self, top, bottom, width, count):
        """Cross the laces on separate planes between two rows of eyelets."""
        y = np.linspace(top, bottom, count)
        for side in (-1, 1):
            x = side * width
            self.tape([(x, top - 8), (x, bottom + 8)], 17, BAND, 5)
            for level in y:
                self.stud(x, level, 5, 13)
            for a, b in zip(y, y[1:]):
                self.tape([(x, a), (-x, b)], 5, STITCH, 10 + side)

    def fan(self, origin, left, right, ribs, width):
        """Spread alternating raised tucks from a single clasp."""
        for i, tip in enumerate(np.linspace(left, right, ribs)):
            self.tape([origin, tip], width, BAND if i % 2 else STITCH, 6 + i % 2)
        self.stud(*origin, 11, 13)

    def scallops(self, down, count, rise):
        x = np.linspace(-101, 101, 23)
        for i in range(count):
            y = down + i * 19 + (rise + 5 * i) * (1 - (x / 101)**2)
            self.tape(np.column_stack((x, y)), 9, BAND if i % 2 else STITCH, 6 + i)

    def flower(self, x, down, radius, count):
        centre = np.array([x, down])
        for i in range(count):
            angle = 2 * np.pi * i / count
            tip = centre + radius * np.array([np.cos(angle), np.sin(angle)])
            petal(self, centre, tip, radius * .25, BAND if i % 2 else CLOTH, 7 + i % 2)
        self.stud(x, down, radius * .21, 17)

    def knot(self, x, down, scale):
        bow(self.surface, *self.xy([x, down]), scale)

    def studs(self, path, count, radius=5):
        for x, y in np.linspace(*path, count):
            self.stud(x, y, radius, 10)

    def wrap(self, hip, width):
        self.tape([(94, 57), (0, 176)], width, STITCH)
        self.tape([(-94, 53), (hip, 325), (-hip, 512)], width, BAND, 8)
        self.stud(hip, 325, 10, 14)

    def buckle(self, x, down, width, height):
        for side in (-1, 1):
            v, h = side * width / 2, side * height / 2
            self.tape([(x + v, down - height / 2), (x + v, down + height / 2)], 6, BUTTON, 11)
            self.tape([(x - width / 2, down + h), (x + width / 2, down + h)], 6, BUTTON, 11)
