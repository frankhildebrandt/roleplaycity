"""A shared last for the skinned adult rigs. Distances are millimetres."""

from math import cos, sin

import numpy as np

from .geometry import Geometry
from .sole import outsole
from .surface import LIGHT, MAIN, SOLE
from .upper import vamp


LEVELS = [80, 115, 145, 180, 215, 260, 310, 365, 425, 480, 540]


def calf_axis(y):
    """Follow the centre line from the ankle through the widest part of the calf."""
    x = np.interp(y, LEVELS, [3, 3, 3, 1, -3, -9, -15, -20, -23, -29, -40])
    z = np.interp(y, LEVELS, [68, 64, 59, 57, 55, 53, 51, 49, 50, 55, 68])
    return x, z


def ease(t):
    a = np.clip(t, 0, 1)
    return a * a * (3 - 2 * a)


class Shoe(Geometry):
    open = False
    shaft = False
    overknee = False

    def sole(self, height=16, heel=0, width=1, toe=0, role=SOLE, rim=LIGHT, style="flat"):
        """Set the last and make the outsole, midsole and heel in a single pass."""
        self.height, self.heel, self.width, self.length = height, heel, width, 270 + toe
        self.style = style
        outsole(self, role, rim)

    def bed(self, z):
        """Follow the pitch of the arch, with a small toe spring at the tip."""
        return self.height + self.heel * ease((190 - z) / 130) + 7 * ease((z - 218) / (self.length - 218))

    def edge(self, z, side=1):
        """Keep the big toe on the medial side of each asymmetric outline."""
        stations = [0, 3, 10, 25, 50, 80, 105, 135, 165, 190, 213, 230,
                    230 + (self.length - 230) * 0.62, self.length - 5, self.length]
        outside = [0, 19, 30, 38, 42, 44, 47, 54, 60, 61, 58, 52, 35, 18, -5]
        inside = [0, -18, -29, -36, -37, -36, -35, -39, -46, -51, -50, -48, -44, -33, -5]
        if self.length >= 290:
            stations[-3:-1] = [230 + (self.length - 230) * 0.5, self.length - 15]
            outside[-3:] = [23, 4, -7]
            inside[-3:] = [-35, -18, -7]
        return self.width * np.interp(z, stations, outside if side > 0 else inside)

    def leg(self, y, angle, extra=0):
        """Sample the outside of a fitted shaft, with allowance for the shin."""
        h = y - self.heel * 0.75 * ease((235 - y) / 110)
        cx, cz = calf_axis(h)
        rx = np.interp(h, LEVELS, [42, 39, 36, 36, 40, 47, 57, 65, 69, 66, 65])
        rz = np.interp(h, LEVELS, [65, 57, 49, 47, 48, 52, 59, 65, 69, 69, 73])
        return cx + sin(angle) * (rx + extra), y, cz + cos(angle) * (rz + extra)

    def upper(self, collar=95, throat=110, toe=42, role=MAIN):
        """Build the leather over the last and leave a 24-point opening for a shaft."""
        self.rise, self.throat, self.toe = collar, throat, toe
        self.collar = vamp(self, role)

    def section(self, z):
        """Return the centre, radius, height and cutout of the quarter or toe box."""
        lo, hi = self.edge(z, -1), self.edge(z)
        rx = max(0.01, (hi - lo) * 0.47)
        start = 13
        if z <= self.throat:
            angle = (2 * z - start - self.throat) / (self.throat - start)
            gap = 0.84 * max(0, 1 - angle * angle) ** 0.5
            lift = self.rise - self.bed(z) - 7 * gap ** 2
            lift *= 0.53 + 0.47 * ease(z / start)
        else:
            gap = 0
            arch = ease((z - self.throat) / (205 - self.throat))
            lift = (self.rise - self.bed(z)) * (1 - arch) + self.toe * arch
            lift *= 1 - 0.63 * ease((z - 211) / (self.length - 211))
        return (lo + hi) / 2, rx, lift / (1 - gap ** 2.6) ** (1 / 2.6), gap

    def top(self, z, x=0):
        cx, rx, lift, _ = self.section(z)
        return self.bed(z) + lift * max(0, 1 - abs((x - cx) / rx) ** 2.6) ** (1 / 2.6)

    def side(self, z, y, side=1):
        cx, rx, lift, _ = self.section(z)
        t = max(0, (y - self.bed(z)) / lift)
        return cx + side * rx * max(0, 1 - t ** 2.6) ** (1 / 2.6)

    def skin_section(self, z):
        """Measure the toe and instep envelope from the two adult feet."""
        stations = [0, 15, 40, 75, 95, 110, 125, 140, 160, 180, 200, 220, 240, 255, 264, 270]
        centre = np.interp(z, stations, [0, 0, 2, 4, 6, 8, 9, 9, 8, 6, 4, 4, -2, -10, -13, -13])
        width = np.interp(z, stations, [0, 23, 31, 35, 37, 38, 40, 43, 48, 50, 50, 46, 41, 28, 12, 0])
        depth = np.interp(z, stations, [5, 65, 120, 144, 128, 104, 87, 73, 58, 47, 39, 33, 28, 23, 17, 0])
        depth *= 1 - (self.bed(z) - 16) / 150 * ease((182 - z) / 60)
        return centre, np.maximum(0.1, width * min(self.width, 1)), np.maximum(0.1, depth)

    def skin(self, z, x=0):
        centre, width, depth = self.skin_section(z)
        return self.bed(z) + depth * np.maximum(0, 1 - abs((x - centre) / width) ** 2.4) ** (1 / 2.4)

    def skin_side(self, z, y, side=1):
        centre, width, depth = self.skin_section(z)
        t = np.maximum(0, (y - self.bed(z)) / depth)
        return centre + side * width * np.maximum(0, 1 - t ** 2.4) ** (1 / 2.4)
