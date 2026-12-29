"""Thin closures sewn in local leg coordinates. Pattern marks are (depth, across) in mm."""

from contextlib import contextmanager

import numpy as np

from bottoms.hardware import Mount
from underwear.panels import BAND, BUTTON, CLOTH, STITCH
from workshop.trim import Trim


class Face(Trim):
    def fly(self):
        """Close the actual waistband and roll the stitching into the base of the fly."""
        y = self.values[self.faces, 1].max() - 0.023
        self.button(0, y, 0.007, 0.002)
        t = np.linspace(0, 1, 17)
        seam = np.linspace(y - 0.012, self.pattern.hip - 0.102, len(t))
        self.tape(np.column_stack((np.zeros_like(t), seam)), 0.004, STITCH)
        self.tape(np.column_stack((0.022 * (1 - t**5), seam)), 0.003, STITCH)

    def line(self, side, start, end, samples=9):
        """Follow the limb axis, mirroring the across measurement at the centre front."""
        depth, across = np.linspace(start, end, samples).T
        return self.leg(side, depth, side * across).T

    def slants(self, curved=False):
        """Set a narrow pair of diagonal or scooped front pocket mouths."""
        for side in (-1, 1):
            t = np.linspace(0, 1, 9)
            x = side * (0.081 + 0.065 * t)
            y = self.pattern.hip + 0.015 - (0.068 * t * (2 - t) if curved else 0.097 * t)
            self.tape(np.column_stack((x, y)), 0.006, STITCH)

    def welt(self, side, depth, *, slope=0, stud=False):
        """Turn the pocket lip over a fine recess, with an optional button beneath."""
        path = self.line(side, (depth + slope, -53), (depth - slope, 46))
        self.tape(path, 0.012, BAND, 0.002, 3)
        self.tape(path + [0, 0.005], 0.003, STITCH, 0.003)
        if stud:
            self.button(*(path[4] - [0, 0.017]), 0.006, 0.002)

    def seat(self, side, depth, width, height, point, offset=0.085):
        """Pin the pocket through the hip crease so its point follows the thigh during a squat."""
        at = np.array([side * offset, self.pattern.hip - depth])
        u = np.linspace(-1, 1, 11)
        top = at + np.column_stack((0.5 * width * u, np.full_like(u, 0.5 * height)))
        tip = at + np.column_stack((0.43 * width * u, -0.5 * height - point * (1 - abs(u))))
        self.patch(top, tip, CLOTH, 0.004, 11)
        self.tape(tip, 0.004, STITCH, 0.005)
        lip = np.linspace(at + [-0.43 * width, 0.40 * height], at + [0.43 * width, 0.40 * height], 10)
        self.tape(lip, 0.006, BAND, 0.005)
        for xy in lip[[0, -1]]:
            self.button(*xy, 0.004, 0.006)
        return at

    def loops(self, top, length, width, across):
        """Catch both ends of a keeper on the waist, leaving a small gap for the belt."""
        t = np.linspace(0, 1, 6)
        for x in across:
            path = np.column_stack((np.full_like(t, x), self.pattern.hip + top - length * t))
            self.tape(path, width, CLOTH, 0.0015 + 0.004 * np.sin(np.pi * t))

    def cinch(self, side, depth, span, slope=0, width=0.021):
        """Catch a short adjustable strap under a thin rectangular slide."""
        path = self.line(side, (depth + slope, -span), (depth - slope, span), 11)
        self.tape(path, width, BAND, 0.003, 3)
        mount = Mount(self, path[4], 0.005)
        mount.buckle(9, width * 500 + 1)
        self.button(*path[-2], 0.004, 0.004)

    def lace(self, height, length):
        """Thread a pair of cords through eyelets and crimp their unequal ends."""
        t = np.linspace(0, 1, 10)
        for side in (-1, 1):
            x = side * (0.012 + 0.019 * t + 0.007 * np.sin(2 * np.pi * t))
            path = np.column_stack((x, self.pattern.hip + height - (length + side * 0.011) * t))
            self.button(*path[0], 0.006, 0.002)
            self.tape(path, 0.005, STITCH, 0.004)
            self.tape(path[-2:], 0.007, BUTTON, 0.005)


@contextmanager
def panel(shell, pattern, angle=0):
    """Project every detail onto the same uncluttered foundation."""
    view = Face(shell, pattern, angle)
    yield view
    view.attach(shell)
