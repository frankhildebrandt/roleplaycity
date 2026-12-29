"""Kimmnaht shaft patterns, with the same seam coordinates as the short boots."""

from math import cos, sin

import numpy as np

from footwear import GOLD, LINING, MAIN, SHADE
from footwear.boots_parts.shaft import Shaft
from footwear.shoe import ease

from .fitting import block
from .upper import opening, upper


class Overknee(Shaft):
    """Continue the vamp opening exactly, keeping the same locations for all the trim."""

    def __init__(self, shoe, profile, crown, drape=None, *, collar, throat, toe, role=MAIN):
        self.shoe = shoe
        shoe.shaft = shoe.overknee = True
        shoe.rise, shoe.throat, shoe.toe = collar, throat, toe
        self.top, ease = profile[-1]
        self.angles = np.linspace(0, 2 * np.pi, 24, endpoint=False)
        shoe.collar = opening(shoe, self.angles)
        self.outward = np.c_[np.sin(self.angles), np.zeros_like(self.angles), np.cos(self.angles)]
        heights, loose = np.array(profile).T
        bend = [240, 290, 345, 395, 430, 460, 480, 500, 520, 540, 560, 580, 600, 625]
        support = [y for y in bend if np.min(abs(heights - y)) >= 8]
        self.levels = [shoe.rise, *np.union1d(heights, support)]
        self.rings = [shoe.collar]
        for y in self.levels[1:]:
            extra = np.interp(y, heights, loose)
            turn = max(0, 1 - (self.top - y) / 80)
            self.rings.append(np.array([self.point(y + turn * crown(a), a, extra, drape)
                                        for a in self.angles]))
        self.quarters = upper(shoe, self.rings, role)
        lip = self.rings[-1]
        shoe.loft(LINING, [lip, lip - 3 * self.outward + [0, 2, 0],
                           lip - (ease + 9) * self.outward + [0, 1, 0]], caps=False)

    def point(self, y, angle, extra, drape):
        """Retain the pitched instep and taper bulky folds on the inside of the leg."""
        if drape:
            y, extra = drape(y, angle, extra)
        facing = max(0, cos(angle)) ** 2
        sock = 5 * ease((self.shoe.heel - 50) / 40) * ease((y - 158) / 54) * ease((277 - y) / 39)
        if y < 235:
            x, _, z = self.shoe.leg(y, angle, extra)
            front = 105 + extra + max(0, 182 - y) * 0.22
            curve = front - self.shoe.leg(y, 0, extra)[2]
            return x, y, z + facing * (curve + sock)
        x, z, radius = block(y)
        radius += extra * (1 - 0.45 * max(0, -sin(angle)) ** 3)
        return x + radius * sin(angle), y, z + radius * cos(angle) + facing * sock


def seam(boot, role, start, end, angle, radius=1.6, lift=2):
    """Run a raised cord along the actual loft and through each bend ring."""
    levels = [start, *(y for y in boot.levels if start < y < end), end]
    path = [boot.at(y, angle(y), lift) for y in levels]
    boot.shoe.tube(role, path, radius, 5)


def button(boot, y, angle, lift=4, role=GOLD, size=6):
    """Seat a domed fastener and its washer on the outer face of a panel."""
    def pin(h):
        return boot.at(y, angle, lift + h)

    boot.shoe.tube(SHADE, [pin(-2), pin(1)], size + 2, 10)
    boot.shoe.tube(role, [pin(0), pin(4)], size, 10)
