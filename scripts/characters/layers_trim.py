"""Shallow appliqués and fasteners for close-fitting fabric."""

import numpy as np

from dresses.applique import Surface
from dresses.bindings import shifted
from dresses.shell import unit
from underwear.panels import BUTTON


class Facing(Surface):
    """Keep the original order of overlapping trims, in units of light fabric layers."""

    relief = 0.28

    def raise_by(self, row, height):
        return super().raise_by(row, height * self.relief + 0.0005 * (np.asarray(height) > 0))

    def patch(self, left, right, trim, lift=0.004, columns=3):
        """Pin wide tapes over convex cloth and keep their return on the centre weights."""
        if columns == 2 and np.linalg.norm(np.subtract(right, left), axis=1).max() > 0.022:
            columns = 3
        grid = np.linspace(left, right, columns)
        along = grid[0, -1] - grid[0, 0]
        across = grid[-1, 0] - grid[0, 0]
        if np.linalg.det([along, across]) * self.outward < 0:
            grid = grid[::-1]
        rows = [self.pin(path, lift) for path in grid]
        centre = (rows[(columns - 1) // 2] + rows[columns // 2]) / 2
        inside = self.raise_by(centre, -lift - 0.004)
        self.shell.facing(rows, [trim] * (columns - 1), inside, closed=False)

    def axes_at(self, centre):
        """Orient a rigid fastener along the closest face of the finished panel."""
        tri = self.values[self.faces, :3]
        nearest = np.linalg.norm(tri.mean(axis=1) - centre[0, :3], axis=1).argmin()
        a, b, c = tri[nearest]
        normal = unit(np.cross(b - a, c - a))
        along = unit(np.cross(normal, [0, 1, 0]))
        across = np.cross(along, normal)
        return along, across, normal

    def button(self, x, y, radius=0.007, lift=0.006):
        """Seat a low dome in the local tangent plane, with its back just inside the cloth."""
        centre = self.pin([[x, y]], 0)
        along, across, normal = self.axes_at(centre)
        angle = np.linspace(0, 2 * np.pi, 8 if radius < 0.010 else 12, endpoint=False)[:, None]
        ring = np.repeat(centre, len(angle), axis=0)
        ring[:, :3] += radius * (np.cos(angle) * along + np.sin(angle) * across)
        height = lift * self.relief + 0.0005
        back = self.shell.add(shifted(ring, -0.0006 * normal))
        front = self.shell.add(shifted(ring, height * normal))
        self.shell.band(front, back, BUTTON)
        for rim, depth in ((front[::-1], height + 0.0006), (back, -0.0006)):
            hub = self.shell.add(shifted(centre, depth * normal))
            self.shell.panel(np.column_stack((rim, np.roll(rim, -1), np.full_like(rim, hub[0]))), BUTTON)
