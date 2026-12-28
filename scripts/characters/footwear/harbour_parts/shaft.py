"""Fit high collars and their linings to the calf before adding hardware."""

import numpy as np

from footwear import LINING, MAIN
from footwear.boots_parts.shaft import Shaft


class TallShaft(Shaft):
    """Keep the inside of a rolled topline parallel to the outside during tucking."""

    def __init__(self, shoe, profile, crown):
        self.shoe = shoe
        self.levels = [shoe.rise, *(y for y, _ in profile)]
        self.top = self.levels[-1]
        self.angles = np.linspace(0, 2 * np.pi, len(shoe.collar), endpoint=False)
        self.outward = np.c_[np.sin(self.angles), np.zeros(len(self.angles)), np.cos(self.angles)]
        self.rings = []
        for y, ease in [(shoe.rise, 1), *profile]:
            turn = np.clip(1 - (self.top - y) / 90, 0, 1)
            self.rings.append(np.array([shoe.leg(y + turn * crown(a), a, ease) for a in self.angles]))

        under = shoe.collar - [0, 22, 0]
        under[:, 0] *= 1.09
        under[:, 2] += 18 * np.maximum(0, np.cos(self.angles)) ** 2
        bridge = (under + self.rings[0]) / 2
        bridge[:, 0] += 1.5 * np.sin(self.angles)
        shoe.loft(MAIN, [under, bridge, *self.rings], caps=False)
        shoe.loft(LINING, [self.rings[-1], self.ring(self.top, -1.5) + [0, 2, 0],
                           self.ring(self.top, -3) + [0, 1, 0], self.ring(self.top - 12, -3)], caps=False)

    def panel(self, role, rows, columns=5, lift=1.5):
        """Subdivide a curving edge before its chords can cut through the calf."""
        dense = []
        for lower, upper in zip(rows, rows[1:]):
            turn = np.max(np.abs(np.subtract(upper[1:], lower[1:])))
            steps = max(1, int(np.ceil(turn / 10)))
            dense.extend(np.linspace(lower, upper, steps, endpoint=False))
        super().panel(role, [*dense, rows[-1]], columns, lift)
