"""Fit the millimetre last to each adult skeleton without moving the shin seam."""

import numpy as np

from complexion import fade


class Fit:
    def __init__(self, model):
        self.model = model
        self.mask = model.points[model.faces, 1].mean(axis=1) < 0.20
        self.ids = np.unique(model.faces[self.mask])
        self.ankle = model.joints["foot_r"]
        self.small = model.gender == "female"
        self.scale = np.array([0.92, 0.903, -0.89] if self.small else [1, 1, -1.04]) * 0.001
        self.floor = model.points[self.ids, 1].min() / self.scale[1]

    def origin(self, y):
        """Track the lateral offset and sweep of the narrower rig's calf."""
        x = np.full_like(y, self.ankle[0])
        z = np.full_like(y, 0.023 if self.small else 0.051)
        if self.small:
            x += np.interp(y, [0, 100, 160, 280, 380, 460], [5, 5, 3, 10, 11, 8]) * 0.001
            z += np.interp(y, [0, 120, 200, 320, 420], [0, 0, 4, 5, 1]) * 0.001
        return np.c_[x, np.zeros_like(y), z]

    def local(self, points):
        """Express either side in the same right-foot coordinate system."""
        local = np.asarray(points, dtype=float).copy()
        local[:, 0] = abs(local[:, 0])
        return (local - self.origin(local[:, 1] / self.scale[1])) / self.scale

    def world(self, points, side):
        world = points * self.scale + self.origin(points[:, 1])
        world[:, 0] *= side
        return world

    def skin(self, shoe, source=None):
        """Raise the heel along the arch and settle the toes onto the pitched footbed."""
        points = self.model.points if source is None else source
        xyz = self.local(points)
        x, y, z = xyz.T
        low = y < 166
        z[low] += (4 - 0.025 * z[low]) * fade(166, 80, y[low])
        if source is not None:
            z[low] -= 0.225 * np.maximum(0, z[low] - 215)
        x[low] -= (6 if self.small else 0) * fade(90, 20, z[low]) * fade(140, 50, y[low])
        x[low] *= 1 + (min(shoe.width, 1) - 1) * fade(166, 80, y[low])
        bed = shoe.bed(z[low])
        cx, width, depth = shoe.skin_section(z[low])
        instep = fade(97, 114, z[low])
        pressure = fade(166, 115, y[low])
        distance = x[low] - cx
        height = (y[low] - self.floor) * (166 - bed) / (166 - self.floor)
        height *= 1 - 0.82 * fade(12, 2, height)
        heel = fade(166, 90, y[low]) * (1 - instep)
        distance /= (1 + (abs(distance) / width) ** 16) ** (heel / 16)
        height *= 1 + (0.065 if self.small else -0.07) * instep * pressure
        radius = (abs(distance / width) ** 2.4 + abs(height / depth) ** 2.4) ** (1 / 2.4)
        fit = (1 + radius ** 20) ** (-instep / 20)
        x[low] = cx + distance * fit
        y[low] = bed + np.maximum(-0.7, height * fit - 0.6 * pressure)
        result = points.copy()
        result[low] = self.world(xyz[low], np.sign(points[low, 0]))
        return result
