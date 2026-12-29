"""Small closed solids pinned to one weighted triangle on a pocket or belt."""

import numpy as np

from dresses.shell import unit
from underwear.panels import BUTTON


class Mount:
    """Keep the proportions of a rigid tool when the underlying leg changes shape."""

    def __init__(self, view, xy, lift):
        self.shell = view.shell
        self.origin = view.pin([xy], lift)

    def vertices(self, offsets):
        rows = np.repeat(self.origin, len(offsets), axis=0)
        rows[:, :3] += offsets * 0.001
        return self.shell.add(rows)

    def bar(self, start, end, radius, role=BUTTON, depth=None, taper=1):
        """Extrude a round rod or a chamfered bar along a tool axis, in millimetres."""
        axis = unit(np.subtract(end, start))
        right = unit(np.array([axis[1], -axis[0], 0]))
        back = np.cross(axis, right)
        if depth:
            u, v = np.array([(1, 0.8), (0.85, 1), (-0.85, 1), (-1, 0.8),
                             (-1, -0.8), (-0.85, -1), (0.85, -1), (1, -0.8)]).T
        else:
            angle = np.linspace(0, 2 * np.pi, 10, endpoint=False)
            u, v = np.cos(angle), np.sin(angle)
        outline = u[:, None] * radius * right + v[:, None] * (depth or radius) * back
        first = self.vertices(start + outline)
        last = self.vertices(end + taper * outline)
        self.shell.band(first, last, role)
        for rim, centre in ((first[::-1], start), (last, end)):
            hub = self.vertices(np.array([centre]))[0]
            self.shell.panel(np.column_stack((rim, np.roll(rim, -1), np.full_like(rim, hub))), role)

    def ring(self, tangent, length, width, wire, tilt=0):
        """Alternate the plane of adjacent links so a chain reads in profile as well."""
        along = unit(np.r_[tangent, 0])
        across = np.cross([0, 0, np.cos(tilt)], along) + [0, 0, np.sin(tilt)]
        normal = np.cross(along, across)
        a = np.linspace(0, 2 * np.pi, 20 if length > 16 else 10, endpoint=False)
        x, y = np.cos(a)[:, None] * along, np.sin(a)[:, None] * across
        path = x * length + y * width
        rows = []
        for t in np.linspace(0, 2 * np.pi, 5, endpoint=False):
            rows.append(self.vertices(path + wire * (np.cos(t) * (x + y) + np.sin(t) * normal)))
        for start, end in zip(rows, rows[1:] + rows[:1]):
            self.shell.band(start, end, BUTTON)

    def buckle(self, width=26, height=16):
        """Fold the prong over one end of a brass frame."""
        for sign in (-1, 1):
            self.bar((-width, sign * height, 0), (width, sign * height, 0), 3, depth=2)
            self.bar((sign * width, -height, 0), (sign * width, height, 0), 3, depth=2)
        self.bar((-width, 0, 0), (4, 0, -3), 2)


class FlushMount(Mount):
    """Lay an eyelet or buckle flat against the slope of a fitted trouser panel."""

    def __init__(self, view, xy, lift):
        super().__init__(view, xy, 0)
        along, across, normal = view.axes_at(self.origin)
        self.axes = np.array([along, across, -0.55 * normal])
        self.origin[:, :3] += view.relief * lift * normal

    def vertices(self, offsets):
        return super().vertices(np.asarray(offsets) @ self.axes)
