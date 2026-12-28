"""Fit raised appliqués to the triangles of a finished garment in the bind pose."""

import numpy as np

from .shell import unit


class Surface:
    def __init__(self, shell, back=False):
        self.shell = shell
        self.outward = 1 if back else -1
        self.values = np.vstack(shell.rows)
        faces = np.vstack(shell.faces)
        corners = self.values[faces, :3]
        a, b, c = corners.transpose(1, 0, 2)
        normals = np.cross(b - a, c - a)
        facing = normals[:, 2] * self.outward > 1e-8
        self.faces = faces[facing]
        self.origin = a[facing, :2]
        self.inverse = np.linalg.inv(np.stack((b - a, c - a), axis=1)[facing, :, :2])

    def raise_by(self, row, height):
        raised = row.copy()
        raised[:, 2] += self.outward * height
        return raised

    def pin(self, xy, lift):
        """Project the pattern onto the outermost layer, interpolating all rig attributes."""
        result = []
        for point in xy:
            coords = np.einsum("ni,nij->nj", point - self.origin, self.inverse)
            test = np.column_stack((1 - coords.sum(axis=1), coords))
            hits = np.where(test.min(axis=1) > -1e-6)[0]
            assert len(hits), ("Pin outside the garment", point)
            values = np.einsum("ij,ijk->ik", test[hits], self.values[self.faces[hits]])
            result.append(values[(values[:, 2] * self.outward).argmax()])
        return self.raise_by(np.array(result), lift)

    def patch(self, left, right, trim, lift=0.004, columns=3):
        """Sew the upper face to a recessed return along its length."""
        grid = np.linspace(left, right, columns)
        along = grid[0, -1] - grid[0, 0]
        across = grid[-1, 0] - grid[0, 0]
        if (along[0] * across[1] - along[1] * across[0]) * self.outward < 0:
            grid = grid[::-1]
        rows = [self.pin(line, lift) for line in grid]
        inside = self.raise_by((rows[0] + rows[-1]) / 2, -lift - 0.004)
        self.shell.facing(rows, [trim] * (columns - 1), inside, closed=False)

    def tape(self, path, width, trim=2, lift=0.004):
        normal = unit(np.gradient(np.array(path), axis=0))[:, ::-1] * [-1, 1]
        self.patch(path - normal * width / 2, path + normal * width / 2, trim, lift, 2)

    def button(self, x, y, radius=0.007, lift=0.006):
        """Give a domed button its own sidewall and a single attachment point."""
        centre = self.pin([[x, y]], lift)
        r = np.linspace(0, 2 * np.pi, 8 if radius < 0.010 else 12, endpoint=False)
        ring = np.repeat(centre, len(r), axis=0)
        ring[:, :2] += radius * np.column_stack((-self.outward * np.cos(r), np.sin(r)))
        back = self.shell.add(self.raise_by(ring, -0.005))
        front = self.shell.add(self.raise_by(ring, 0.002))
        self.shell.band(front, back, 4)
        for rim, depth in ((front[::-1], 0.004), (back, -0.005)):
            hub = self.shell.add(self.raise_by(centre, depth))
            self.shell.panel(np.column_stack((rim, np.roll(rim, -1), np.full_like(rim, hub[0]))), 4)


# Front-only patterns in the top and trouser generators use this name.
Front = Surface
