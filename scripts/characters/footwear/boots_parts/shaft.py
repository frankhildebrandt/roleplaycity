"""Fit the shaft to the last and pin its trim to the actual boot surface."""

from math import cos, radians, sin

import numpy as np

from footwear import LINING, MAIN

from .trim import facing


class Shaft:
    """Work in millimetres up the leg and degrees around it, starting at the shin."""

    def __init__(self, shoe, profile, crown=None):
        self.shoe = shoe
        self.levels = [shoe.rise, *(y for y, _ in profile)]
        self.top, ease = profile[-1]
        self.angles = np.linspace(0, 2 * np.pi, len(shoe.collar), endpoint=False)
        self.outward = np.c_[np.sin(self.angles), np.zeros(len(self.angles)), np.cos(self.angles)]
        ankle = np.array([shoe.leg(shoe.rise, a, profile[0][1] * 0.6) for a in self.angles])
        self.rings = [ankle]
        for y, extra in profile:
            blend = max(0, 1 - (self.top - y) / 80)
            self.rings.append(np.array([
                shoe.leg(y + (blend * crown(a) if crown else 0), a, extra) for a in self.angles
            ]))
        heel = ankle.copy()
        heel[:, 0] *= 0.94
        heel[:, 1] -= 19
        heel[:, 2] += 2 + 13 * np.maximum(0, np.cos(self.angles)) ** 2
        shoe.loft(MAIN, [shoe.collar - [0, 34, 0], heel, *self.rings], caps=False)
        lip = self.rings[-1]
        shoe.loft(LINING, [lip, lip - 3 * self.outward + [0, 2, 0],
                           lip - (ease + 9) * self.outward + [0, 1, 0]], caps=False)

    def ring(self, y, lift=0):
        """Interpolate between fitted rings so trim follows padding and shaped tops."""
        i = np.clip(np.searchsorted(self.levels, y), 1, len(self.levels) - 1)
        t = (y - self.levels[i - 1]) / (self.levels[i] - self.levels[i - 1])
        points = self.rings[i - 1] * (1 - t) + self.rings[i] * t
        return points + lift * self.outward

    def at(self, y, angle, lift=1.5):
        """Locate a stitch or stud between two columns of the shaft."""
        ring = self.ring(y)
        i, t = divmod(angle * len(ring) / 360, 1)
        p = ring[int(i) % len(ring)] * (1 - t) + ring[(int(i) + 1) % len(ring)] * t
        return p + lift * np.array([sin(radians(angle)), 0, cos(radians(angle))])

    def band(self, role, *rows):
        self.shoe.loft(role, [self.ring(y, lift) for y, lift in rows], caps=False)

    def panel(self, role, rows, columns=5, lift=1.5):
        """Span an angular interval at each height of a gusset, tongue or strap."""
        angles = np.array([np.linspace(left, right, columns) for _, left, right in rows])
        points = [[self.at(y, a, lift) for a in arc] for (y, _, _), arc in zip(rows, angles)]
        phase = np.radians(angles)
        normal = np.stack((np.sin(phase), np.zeros_like(phase), np.cos(phase)), axis=-1)
        facing(self.shoe, role, points, -normal * (lift + 0.5))
