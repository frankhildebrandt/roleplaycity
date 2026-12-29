"""Close-fitting quarters, rolled collars and economical facings for Docklauf lasts."""

from math import pi

import numpy as np

from footwear import LINING, THREAD
from footwear.geometry import strips, unit
from footwear.shoe import ease
from footwear.track_parts.upper import Upper as Trainer


def facing(s, role, outer, inner, side):
    """Reuse the entire top perimeter when turning the leather back into the shoe."""
    rows, columns = outer.shape[:2]
    ids = np.arange(rows * columns).reshape(rows, columns)
    edge = np.r_[ids[0], ids[1:, -1], ids[-1, -2::-1], ids[-2:0:-1, 0]]
    rim = np.r_[edge, ids.size + np.arange(len(edge))]
    faces = np.vstack((strips(rows, columns, False), rim[strips(2, len(edge), True)][:, ::-1]))
    points = np.vstack((outer.reshape(-1, 3), inner.reshape(-1, 3)[edge]))
    s.mesh(role, points, faces if side < 0 else faces[:, ::-1])


class Upper(Trainer):
    """Meet a full boot shaft or shape a small rolled opening around the ankle."""

    def at(self, z, angle, side=1, lift=0):
        """Round the ankle transition into the broader heel and instep of a boot."""
        point = super().at(z, angle, side, lift)
        if self.s.shaft:
            t = ease((point[1] - self.s.rise + 39) / 34) * ease((159 - z) / 33)
            point[0] += 0.135 * (point[0] - 3) * t
            rear = min(0.8 * z, 10.5) * ease((80 - z) / 66)
            front = ease((z - 72) / 46)
            point[1] += 6 * front * t * ease((self.s.throat + 19 - z) / 19)
            point[2] = z - lift * ease((24 - z) / 18) + t * (9 * front - rear)
        return point

    def roll(self, role=LINING, width=4):
        """Fold the lip from the quarter into one recessed, closed lining."""
        rim = self.s.collar
        axis = unit((rim - rim.mean(axis=0)) * [1, 0, 0.7])
        front = ease((np.cos(np.arange(len(rim)) * 2 * pi / len(rim)) - 0.46) / 0.42)
        crest = rim + front[:, None] * [-4, 0, 129 - self.s.throat] + [0, 1, 0]
        roll = [crest + width * (axis * out + [0, up, 0]) for out, up in
                ((0.95, -0.5), (0.8, 0.55), (-0.25, 0.88), (-1, 0.3))]
        self.s.loft(role, [rim, *roll], caps=False)
        inside = rim - axis * (width + 2) - [0, 17, 0]
        self.s.loft(LINING, [roll[-1], inside], caps=False)
        i = np.arange(len(inside))
        floor = np.c_[i, np.roll(i, -1), np.full_like(i, len(i))]
        self.s.mesh(LINING, np.vstack((inside, inside.mean(axis=0) - [0, 6, 0])), floor)

    def panels(self, profile, lift, sides):
        """Sample curved overlays more densely at the rear quarter and at steep corners."""
        rows = [profile[0]]
        for left, right in zip(profile, profile[1:]):
            dz, da, db = np.abs(np.subtract(right, left))
            steps = max(1, int(np.ceil(max(dz / (8 if left[0] < 14 else 19), da / 20, db / 20))))
            rows.extend(np.linspace(left, right, steps + 1)[1:])
        columns = max(3, 1 + int(np.ceil(max(b - a for _, a, b in profile) / 18)))
        spans = [(z, np.linspace(a, b, columns)) for z, a, b in rows]
        for side in sides:
            yield np.array([[[self.at(z, t, side, h) for t in arc] for z, arc in spans]
                            for h in (lift, -1.5)])

    def panel(self, role, profile, lift=2, sides=(-1, 1)):
        for side, (outer, inner) in zip(sides, self.panels(profile, lift, sides)):
            facing(self.s, role, outer, inner, side)

    def counter(self, role, profile, lift=3):
        """Join the two side panels around the heel with a single curved backstay."""
        left, right = self.panels(profile, lift, (-1, 1))
        back = np.array([self.at(z, 0, 1, lift) for z in (1, 3, 6, 9, 13)])
        line = np.linspace(left[0, 0], right[0, 0], 9)[1:-1]
        rear = np.interp(line[0, :, 1], back[:, 1], back[:, 2]) - 1
        t = np.linspace(-0.75, 0.75, len(line))[:, None]
        line[:, :, 2] += (rear - line[0, :, 2]) * (1 - t*t)**0.65
        bridge = np.stack((line, line + [0, 0, lift + 2]))
        outer, inner = np.concatenate((left[:, ::-1], bridge, right), axis=1)
        facing(self.s, role, outer, inner, 1)

    def cap(self, role, center, sweep, *, thread=THREAD):
        """Match the cap to the same thirteen meridians as the underlying toe box."""
        angles = np.arange(-90, 91, 15)
        self.guard(role, angles, center - sweep * (angles / 90)**2, thread)
