"""Small closed fabric forms in local joint coordinates. Lengths are in metres."""

import numpy as np

from dresses.shell import unit

from .fabric import ACCENT
from .ornaments import rigid


TAGS = ("", "Accent", "Plush", "Ink", "Milk", "Rose", "Gold", "Sea", "Iris")
PLUSH, INK, MILK, ROSE, GOLD, SEA, IRIS = (i * ACCENT for i in range(2, len(TAGS)))


def circle(n):
    """Sample a closed ring without duplicating the seam vertex."""
    angle = np.arange(n) * (2 * np.pi / n)
    return np.cos(angle), np.sin(angle)


def cap(shell, rim, point, material):
    """Close a rim with one pole, including tapered ends without collapsed triangles."""
    hub, = shell.add(point[None])
    shell.panel(np.column_stack((rim, np.roll(rim, -1), np.full_like(rim, hub))), material)


class Plush:
    """Attach an entire sewn accessory to one joint with its own local origin."""

    def __init__(self, shell, model, bone, offset=(0, 0, 0)):
        self.shell, self.model, self.bone = shell, model, bone
        self.origin = model.joints[bone] + offset

    def skin(self, points):
        return rigid(self.model, self.bone, points)

    def rows(self, rings, material, poles=None):
        """Stitch consecutive rings and close both ends with their matching winding."""
        colors = np.broadcast_to(material, len(rings) - 1)
        if poles is None:
            poles = rings[[0, -1]].mean(axis=1)
        ends = self.skin(self.origin + poles)
        points = self.origin + rings.reshape(-1, 3)
        rows = self.shell.add(self.skin(points)).reshape(rings.shape[:2])
        for a, b, color in zip(rows[:-1], rows[1:], colors, strict=True):
            self.shell.band(a, b, color)
        cap(self.shell, rows[0, ::-1], ends[0], colors[0])
        cap(self.shell, rows[-1], ends[1], colors[-1])

    def oval(self, center, radii, material, n=12, steps=7, tilt=0, yaw=0):
        """Turn an oval in the plane of the face, keeping its poles on the same axis."""
        c, s = circle(n)
        lat = np.arange(1, steps)[:, None] * np.pi / steps - np.pi / 2
        rings = np.stack((np.cos(lat) * c, np.sin(lat) + 0 * c, -np.cos(lat) * s), axis=-1)
        ct, st = np.cos(tilt), np.sin(tilt)
        turn = np.diag(radii) @ [[ct, st, 0], [-st, ct, 0], [0, 0, 1]]
        c, s = np.cos(yaw), np.sin(yaw)
        turn = turn @ [[c, 0, s], [0, 1, 0], [-s, 0, c]]
        self.rows(center + rings @ turn, material, center + np.array([[0, -1, 0], [0, 1, 0]]) @ turn)

    def loft(self, profile, material, n=14):
        """Sweep horizontal ellipses along a profile of x, height, depth and two radii."""
        x, y, z, width, reach = np.asarray(profile).T[:, :, None]
        c, s = circle(n)
        self.rows(np.stack((x + width * c, y + 0 * c, z - reach * s), axis=-1), material)

    def cord(self, path, radius, material, n=7):
        """Carry the previous cross section around bends in piping, tails and manes."""
        path = np.asarray(path)
        axis = unit(np.gradient(path, axis=0))
        first = np.eye(3)[np.argmin(abs(axis[0]))]
        u = []
        for tangent in axis:
            first = unit(first - tangent * np.dot(first, tangent))
            u.append(first)
        u = np.asarray(u)
        v = np.cross(axis, u)
        c, s = circle(n)
        out = u[:, None] * c[:, None] + v[:, None] * s[:, None]
        self.rows(path[:, None] + out * np.asarray(radius).reshape(-1, 1, 1), material)

    def curl(self, path, radius, material, n=8):
        """Round the control polygon and its taper together, preserving the two endpoints."""
        knots = np.column_stack((path, radius))
        a, b = knots[:-1], knots[1:]
        pairs = np.stack((0.75 * a + 0.25 * b, 0.25 * a + 0.75 * b), axis=1)
        fillet = np.vstack((knots[0], pairs.reshape(-1, 4), knots[-1]))
        self.cord(fillet[:, :3], fillet[:, 3], material, n)
