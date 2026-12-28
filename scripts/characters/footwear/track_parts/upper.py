"""Scoop a trainer around the ankle and place overlays on its rounded shoulders."""

from math import acos, asin, cos, pi, sin

import numpy as np

from footwear import LINING, MAIN, THREAD
from footwear.boots_parts.trim import facing
from footwear.geometry import unit
from footwear.shoe import ease


def follow(profile):
    """Keep long diagonal cuts close to the last between the designer's control points."""
    for left, right in zip(profile, profile[1:]):
        delta = np.abs(np.subtract(left, right))
        spacing = 3 if left[0] < 14 else 13
        steps = max(1, int(np.ceil(max(delta[0] / spacing, delta[1:].max() / 18))))
        yield from np.linspace(left, right, steps, endpoint=False)
    yield profile[-1]


class Upper:
    """Angles run from the opening or the centre seam (0) down to the sole (90)."""

    def __init__(self, shoe, collar, throat, toe, *, back=0, scoop=0):
        self.s = shoe
        self.back, self.scoop = back, scoop
        guard = 104 + 0.5 * (shoe.height + shoe.heel)
        self.gusset = 0 if shoe.shaft else max(0, guard - collar)
        shoe.rise, shoe.throat, shoe.toe = collar + self.gusset, throat, toe
        opening = 13 + (throat - 13) * (1 + np.cos(np.linspace(0, pi, 13))) / 2
        shoulder = np.linspace(throat, 214, 8)
        self.nose = [*np.linspace(214, shoe.length - 13, 5), shoe.length - 7, shoe.length - 3, shoe.length - 1]
        rim = []
        for side in (1, -1):
            rows = [[self.at(z, a, side) for a in range(0, 91, 15)] for z in opening]
            shoe.grid(MAIN, rows)
            rim.extend(row[0] for row in (rows if side == 1 else rows[-2:0:-1]))
        shoe.collar = np.array(rim)
        self.closed((1, 3, 6, 9, 13), -1)
        self.closed([*shoulder[:-1], *self.nose], 1)

    def at(self, z, angle, side=1, lift=0):
        """Use the same last as the laces, lowering the quarters below the Achilles tab."""
        s = self.s
        center, width, height, gap = s.section(z)
        start = asin(gap ** 1.3)
        a = acos(cos(start) * cos(pi * angle / 180))
        rear = self.back * ease((s.throat - z) / 85)
        scoop = self.scoop * gap**2 + self.gusset * ease((s.throat - z) / 45)
        height += (rear - scoop) / cos(start)**(1 / 1.3)
        height *= 1 - 0.63 * ease((z - s.length + 10) / 10)
        x = sin(a)**(1 / 1.3)
        y = cos(a)**(1 / 1.3)
        point = np.array([center + side * (width + lift) * x,
                          s.bed(z) + (height + lift) * y - 0.8 * x**16,
                          z - lift * ease((24 - z) / 18)])
        if s.shaft:
            blend = ease((point[1] - s.rise + 44) / 37)
            point[0] += side * gap * (45 - width) * blend
            point[2] -= 6 * blend * ease((80 - z) / 66)
        return point

    def arch(self, z, a, lift=0):
        return self.at(z, abs(a), -1 if a < 0 else 1, lift)

    def closed(self, stations, end):
        """Share the crown normals across the front and close the tip against the welt."""
        rows = [[self.arch(z, a) for a in range(-90, 91, 15)] for z in stations]
        self.s.grid(MAIN, rows)
        self.end(MAIN, np.array(rows[0] if end < 0 else rows[-1]), end)

    def end(self, role, row, sign):
        center = row.mean(axis=0) + [0, 0, sign * 0.8]
        i = np.arange(len(row))
        faces = np.c_[i, (i + 1) % len(i), np.full_like(i, len(i))]
        self.s.mesh(role, np.vstack((row, center)), faces[:, ::-1] if sign > 0 else faces)

    def roll(self, role=LINING, width=4):
        """Roll the padded lip into the opening and recess the lining behind the sock."""
        rim = self.s.collar
        axis = unit((rim - rim.mean(axis=0)) * [1, 0, 0.7])
        front = ease((np.cos(np.arange(len(rim)) * pi / 12) - 0.46) / 0.42)
        throat = np.array([-4, 0, 129 - self.s.throat])
        crest = rim + front[:, None] * throat + [0, 1, 0]
        rings = [crest + width * (axis * out + [0, up, 0]) for out, up in
                 ((0.84, -0.4), (1, 0.05), (0.58, 0.74), (-0.3, 0.88), (-1, 0.46))]
        self.s.loft(MAIN, [rim - axis - [0, width + 2, 0],
                           rim + axis * (width * 0.55) - [0, width * 0.65, 0], rings[0]], caps=False)
        self.s.loft(role, rings, caps=False)
        inside = rim - axis * (width + 2) - [0, 17, 0]
        self.s.loft(LINING, [rings[-1], inside], caps=False)
        i = np.arange(len(rim))
        floor = np.c_[i, (i + 1) % len(i), np.full_like(i, len(i))]
        self.s.mesh(LINING, np.vstack((inside, inside.mean(axis=0) - [0, 6, 0])), floor)

    def panel(self, role, profile, lift=2, sides=(-1, 1)):
        """Return the margins of a shaped reinforcement into the underlying quarter."""
        columns = max(3, int(np.ceil(max(b - a for _, a, b in profile) / 14)) + 1)
        spans = [(z, np.linspace(a, b, columns)) for z, a, b in follow(profile)]
        for side in sides:
            outer = np.array([[self.at(z, t, side, lift) for t in arc] for z, arc in spans])
            inner = np.array([[self.at(z, t, side, -1.5) for t in arc] for z, arc in spans])
            facing(self.s, role, outer, inner - outer)

    def seam(self, role, line, radius=1.1, lift=2.5):
        samples = list(follow(line))
        for side in (-1, 1):
            self.s.tube(role, [self.at(z, a, side, lift) for z, a in samples], radius, 5)

    def cap(self, role, center, sweep, *, bias=0, thread=THREAD):
        """Wrap an asymmetric toe guard around the sprung nose, burying its back edge."""
        angles = np.arange(-90, 91, 10)
        start = center - sweep * (angles / 90)**2 + bias * angles / 90
        self.guard(role, angles, start, thread)

    def guard(self, role, angles, start, thread=None):
        """Join every finger of the rand to the same uninterrupted front cap."""
        shoulder = self.s.length - 13
        rows = []
        for t, lift in ((0, -0.5), (0.02, 2.2), (0.25, 2.2), (0.5, 2.2), (0.75, 2.2), (1, 2.2)):
            rows.append([self.arch(z + t * (shoulder - z), a, lift) for a, z in zip(angles, start)])
        for z, ahead in zip(self.nose[-3:], (0.4, 1.0, 1.5)):
            rows.append([self.arch(z, a, 2.2) + [0, 0, ahead] for a in angles])
        self.s.grid(role, rows)
        self.end(role, np.array(rows[-1]), 1)
        if thread is not None:
            self.s.tube(thread, [self.arch(z + 4, a, 2.8) for a, z in zip(angles, start)], 1.05, 5)
