"""A continuous boot shell from the sprung toe to the shaped ankle cuff."""

import numpy as np

from footwear import LINING, MAIN
from footwear.boots_parts.shaft import Shaft
from footwear.geometry import unit
from footwear.shoe import ease


def vamp(s, ankle, toe):
    """Draw each successive outline back over the toes and into the shin."""
    run = np.array([s.length, s.length - 5, 230 + (s.length - 230) * 0.62, 230, 200,
                    165, 135, 105, 82, 64, 50, 38, 27, 17, 10, 3, 0])
    z = np.r_[run, run[-2:0:-1]]
    x = 0.93 * np.r_[s.edge(run), s.edge(run[-2:0:-1], -1)]
    front = ease((z - 63) / (s.length - 76))
    high = s.height + toe
    slope = s.rise - high
    inset = z + 0.024 * (135 - z)
    rows = [np.c_[x, s.bed(inset) - 3.5, inset]]
    for retreat, level, crown in (
        (0.012, 0.16, s.height + 0.45 * toe),
        (0.055, 0.29, high - 8),
        (0.15, 0.4, high - 2),
        (0.30, 0.49, high),
        (0.47, 0.57, high + 0.04 * slope),
        (0.64, 0.65, high + 0.15 * slope),
        (0.79, 0.74, high + 0.33 * slope),
        (0.92, 0.86, high + 0.62 * slope),
    ):
        depth = z + (ankle[:, 2] - z) * retreat
        width = x + (ankle[:, 0] - x) * retreat
        width *= 1 - 0.08 * front * np.sin(np.pi * retreat)
        height = s.bed(depth) * (1 - level) + s.rise * level
        height += front * (crown - height[0])
        height -= 9 * front * (width / 53) ** 2 * np.sin(np.pi * level)
        rows.append(np.c_[width, height, depth])
    return rows


class Boot(Shaft):
    """Keep the collar fittings of a Shaft while lofting the instep and leg together."""

    def __init__(self, shoe, rise, toe, profile, crown):
        self.shoe, shoe.rise = shoe, rise
        self.levels = [rise, *(y for y, _ in profile)]
        self.top, allowance = profile[-1]
        self.angles = np.arange(32) * np.pi / 16
        self.outward = np.c_[np.sin(self.angles), np.zeros(32), np.cos(self.angles)]
        self.rings = []
        for y, extra in [(rise, 2), *profile]:
            t = (y - rise) / (self.top - rise)
            self.rings.append(np.array([shoe.leg(y + t * crown(a), a, extra) for a in self.angles]))
        rows = [*vamp(shoe, self.rings[0], toe), *self.rings]
        shoe.loft(MAIN, rows, caps=False)
        lip = rows[-1]
        shoe.loft(LINING, [lip, lip - 3 * self.outward + [0, 1.6, 0],
                           lip - (allowance + 9) * self.outward], caps=False)
        self.rows = np.array(rows)
        tangent = np.roll(self.rows, -1, axis=1) - np.roll(self.rows, 1, axis=1)
        self.normal = unit(np.cross(tangent, np.gradient(self.rows, axis=0)))

    def point(self, row, column, lift):
        """Fit overlays to a vamp contour, counting columns from the centre of the toe."""
        i = min(int(row), len(self.rows) - 2)
        j = int(np.floor(column))
        n = len(self.angles)
        corners = slice(i, i + 2), [j % n, (j + 1) % n]
        a, b = self.rows[corners] + lift * self.normal[corners]
        left, right = a + (row - i) * (b - a)
        return left + (column - j) * (right - left)

    def panel_on_vamp(self, role, path, lift=1.6):
        """Roll both edges of an overlay back into the same underlying surface."""
        steps = 2 * int(max(high - low for _, low, high in path)) + 3
        rows = [[self.point(low + (high - low) * t, j, lift if 0 < t < 1 else -0.5)
                 for j, low, high in path] for t in (0, *np.linspace(0.03, 0.97, steps), 1)]
        self.shoe.grid(role, rows)
