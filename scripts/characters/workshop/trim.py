"""Flat fabric appliqués and low-profile closures projected onto a finished garment."""

from contextlib import contextmanager

import numpy as np

from bottoms.applique import Panel
from dresses.shell import strip, unit
from underwear.panels import BAND, BUTTON, STITCH


class Trim(Panel):
    def patch(self, left, right, trim, lift=0.002, columns=3):
        """Give both faces independent normals and close the perimeter with a 0.8 mm edge."""
        grid = np.linspace(left, right, columns)
        dx, dy = grid[0, -1] - grid[0, 0]
        u, v = grid[-1, 0] - grid[0, 0]
        if dx * v > dy * u:
            grid = grid[::-1]
        rows = np.vstack([self.pin(line, lift) for line in grid])
        ids = np.arange(len(rows)).reshape(columns, -1)
        faces = np.vstack([strip(a, b, False) for a, b in zip(ids, ids[1:])])
        rim = np.r_[ids[0, :-1], ids[:-1, -1], ids[-1, :0:-1], ids[:0:-1, 0]]
        inside = self.raise_by(rows, -0.0008)
        self.shell.panel(self.shell.add(rows)[faces], trim)
        self.shell.panel(self.shell.add(inside)[faces[:, ::-1]], trim)
        self.shell.band(self.shell.add(inside[rim]), self.shell.add(rows[rim]), trim)

    def tape(self, path, width, trim, lift=0.002, columns=2):
        """Sample the middle of broad straps as well as both edges over curved cloth."""
        normal = unit(np.gradient(path, axis=0))[:, ::-1] * [-1, 1]
        self.patch(path - normal * width / 2, path + normal * width / 2, trim, lift, columns)

    def button(self, x, y, radius=0.006, lift=0.003):
        """Press a thin snap at a single attachment point so the cap stays round."""
        centre = self.pin([[x, y]], lift)
        angle = np.linspace(0, 2 * np.pi, 10, endpoint=False)
        ring = np.repeat(centre, len(angle), axis=0)
        ring[:, :2] += radius * np.column_stack((np.cos(angle), np.sin(angle)))
        cap = self.raise_by(ring, 0.0016)
        self.shell.band(self.shell.add(cap), self.shell.add(ring), BUTTON)
        for edge, height in ((cap[::-1], 0.0018), (ring, 0)):
            ids = self.shell.add(edge.copy())
            hub = self.shell.add(self.raise_by(centre, height))
            self.shell.panel(np.column_stack((ids, np.roll(ids, -1), np.full_like(ids, hub[0]))), BUTTON)

    def zipper(self, path, lift=0.002):
        """Lay the metal teeth close to the placket and let the short pull lie flat."""
        self.tape(path, 0.013, BAND, lift)
        self.tape(path, 0.0035, BUTTON, lift + 0.0012)
        self.button(*path[0], 0.005, lift + 0.002)
        self.tape(np.linspace(path[0], path[0] + [0.004, -0.022], 4), 0.006, BUTTON, lift + 0.003)

    def fly(self):
        """Set a recessed snap below the belt and topstitch a curved fly shield."""
        hip = self.pattern.hip
        t = np.linspace(0, 1, 16)
        edge = np.column_stack((0.022 * (1 - t**5), hip - 0.008 - 0.094 * t))
        self.tape(edge, 0.003, STITCH)
        self.tape(np.linspace([0, hip - 0.007], [0, hip - 0.102], 14), 0.004, STITCH)
        self.button(0, hip + 0.005, 0.007, 0.0015)


@contextmanager
def panel(shell, pattern, angle=0):
    """Keep the foundation as the only projection surface, even for overlapping details."""
    view = Trim(shell, pattern, angle)
    yield view
    view.attach(shell)
