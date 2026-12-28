"""Join a knitted or padded ankle directly to the quarter without an overlapping shell."""

import numpy as np

from footwear import LINING, MAIN
from footwear.boots_parts.shaft import Shaft
from footwear.shoe import ease


class Sleeve(Shaft):
    """Use the boot trim coordinates but start at the actual cut edge of the trainer."""

    def __init__(self, shoe, profile, crown):
        self.shoe = shoe
        self.levels = [shoe.rise, *(y for y, _ in profile)]
        self.top, padding = profile[-1]
        self.angles = np.linspace(0, 2 * np.pi, len(shoe.collar), endpoint=False)
        self.outward = np.c_[np.sin(self.angles), np.zeros_like(self.angles), np.cos(self.angles)]
        self.rings = [shoe.collar]
        for y, extra in profile:
            blend = (y - shoe.rise) / (self.top - shoe.rise)
            self.rings.append(np.array([shoe.leg(y + blend * crown(a), a, extra) for a in self.angles]))
        shoe.loft(MAIN, self.rings, caps=False)
        rim = self.rings[-1]
        shoe.loft(LINING, [rim, rim - 3 * self.outward + [0, 2, 0],
                           rim - (padding + 9) * self.outward + [0, 1, 0]], caps=False)

    def bolster(self, role, *levels):
        """Recess the front of the ankle padding under the tongue and its eyelets."""
        taper = ease((0.75 - np.cos(self.angles)) / 0.42)
        rings = [self.ring(y) + (taper * (d + 1) - 1)[:, None] * self.outward for y, d in levels]
        self.shoe.loft(role, rings, caps=False)
