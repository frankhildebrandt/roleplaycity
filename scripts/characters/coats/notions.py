"""Fit raised tapes, pocket bags and fasteners to the jacket in shoulder-relative millimetres."""

import numpy as np

from complexion import fade
from dresses.applique import Surface
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


class Panel:
    """Keep the original projection surface even when two strips cross at different heights."""

    def __init__(self, shell, shoulder, back=False):
        self.surface = Surface(shell, back)
        self.shell = shell
        self.shoulder = shoulder

    def xy(self, points):
        """Grade wide pockets into the shorter rig's waist without moving the open edges."""
        x, down = np.asarray(points, dtype=float).T
        if self.shoulder < 1.4:
            waist = fade(55, 144, down) * fade(387, 272, down)
            x = x - 0.39 * waist * np.sign(x) * np.maximum(0, abs(x) - 96)
        return np.stack((0.001 * x, self.shoulder - 0.001 * down), axis=-1)

    def tape(self, path, width, role=BAND, lift=6):
        """Subdivide long runs to follow the chest and abdomen in a bent pose."""
        coords = self.xy(path)
        rows = []
        for start, end in zip(coords, coords[1:]):
            count = int(np.ceil(np.linalg.norm(end - start) / 0.022))
            rows.extend(np.linspace(start, end, count, endpoint=False))
        self.surface.tape(np.array([*rows, coords[-1]]), width * 0.001, role, lift * 0.001)

    def patch(self, left, right, role=CLOTH, lift=7, columns=4):
        self.surface.patch(self.xy(left), self.xy(right), role, lift * 0.001, columns)

    def stud(self, x, y, radius=7, lift=10):
        self.surface.button(*self.xy([x, y]), radius * 0.001, lift * 0.001)

    def pocket(self, x, y, width, height, flap=True):
        """Shape a bellows pocket with two mitred corners and a snapped flap."""
        half = width / 2
        edge = np.linspace([half, y], [half, y + height - 12], 5)
        edge = np.vstack((edge, [half - 12, y + height]))
        left, right = edge * [-1, 1] + [x, 0], edge + [x, 0]
        self.patch(left, right, CLOTH, 10, 5)
        self.tape(left, 5, STITCH, 13)
        self.tape(right, 5, STITCH, 13)
        a = np.linspace([x - half, y], [x + half, y], 7)
        if not flap:
            self.tape(a, 13, BAND, 14)
            return
        b = a + [0, 24]
        b[:, 1] += 12 * (1 - abs(b[:, 0] - x) / half)
        self.patch(a - [0, 5], b, BAND, 16, 3)
        self.stud(x, y + 22, 6, 21)

    def zip(self, start, end):
        """Lay a contrasting track down the zip tape and lift the tab clear of both."""
        self.tape([start, end], 22, STITCH, 6)
        self.tape([start, end], 6, BUTTON, 9)
        x, y = start
        self.tape([(x, y), (x + 5, y + 34)], 12, BAND, 15)
        self.stud(x + 5, y + 31, 5, 18)

    def placket(self, x, y, end, count):
        self.tape([(x, y), (x, end)], 29, STITCH, 6)
        for level in np.linspace(y + 21, end - 18, count):
            self.stud(x, level, 8, 12)

    def welts(self, y, length=110):
        for side in (-1, 1):
            line = [(side * 125, y), (side * 67, y + length)]
            self.tape(line, 24, BAND, 8)
            self.tape(line, 7, STITCH, 12)
            self.stud(*line[0], 5, 14)

    def cords(self):
        """Use unequal pull lengths and weighted ends to break the symmetry of the hood."""
        for side in (-1, 1):
            x = side * 48
            tip = (x + 7, 147 + side * 22)
            self.tape([(x, 22), (x + side * 11, 76), tip], 7, BAND, 14)
            self.stud(x, 22, 8, 16)
            self.stud(*tip, 6, 18)

    def lapels(self, length, gap):
        """Turn the lapels into two long points with a notched upper edge."""
        for side in (-1, 1):
            y = np.linspace(13, length, 11)
            outer = np.interp(y, [13, 61, 93, length], [95, 137, 113, gap + 5])
            inner = np.interp(y, [13, 115, length], [59, gap + 13, gap])
            a, b = (np.column_stack((x * side, y)) for x in (inner, outer))
            self.patch(a, b, STITCH, 11, 5)
            self.tape(b, 7, BAND, 16)
            self.stud(side * 108, 57, 7, 19)

    def collar_points(self):
        for side in (-1, 1):
            a = np.linspace([side * 39, 8], [side * 97, 91], 6)
            b = np.linspace([side * 89, -12], [side * 103, 91], 6)
            self.patch(a, b, BAND, 14)
            self.stud(side * 92, 72, 5, 19)
