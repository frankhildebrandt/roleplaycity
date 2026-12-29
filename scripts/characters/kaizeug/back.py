"""Fit raised seams and pads to the articulated back of an existing glove."""

import numpy as np

from barber.face import locate
from dresses.shell import unit
from footwear.geometry import strips
from gltf import normals


class Back:
    def __init__(self):
        self.patches = []

    def panel(self, x, z, height, role):
        """Draw a rectangular grid across the knuckles in the local palm frame."""
        x, z, height = np.broadcast_arrays(x, z, height)
        self.patches.append((np.c_[x.ravel(), z.ravel(), height.ravel()], strips(*x.shape, False), role))

    def sew(self, piece, arm):
        """Transfer all four morphs and the finger weights from the same three underlying vertices."""
        if not self.patches:
            return
        v = piece.values
        faces = piece.faces[piece.material >= 0]
        local = v["palm"][faces]
        points = np.vstack([patch for patch, _, _ in self.patches])
        hit, bary = locate(points[:, :2], local[:, :, [0, 2]], local[:, :, 1], near=48)
        base = faces[hit]

        def sample(data):
            return np.einsum("ni,nij->nj", bary, data[base])

        assert np.max(abs(sample(v["palm"])[:, [0, 2]] - points[:, :2])) < 0.001
        grid, roles, first = [], [], 0
        for patch, triangles, role in self.patches:
            grid.append(first + triangles)
            roles.append(np.full(len(triangles), role))
            first += len(patch)
        grid = np.vstack(grid)
        if arm.sign > 0:
            grid = grid[:, ::-1]
        piece.faces = np.vstack((piece.faces, len(piece.points) + grid))
        piece.material = np.concatenate((piece.material, *roles))
        base_points = sample(v["outer"])
        outward = unit(sample(v["normal"]))
        outer = base_points + 0.001 * points[:, 2:] * outward
        for key in ("weights", "fabric_uv", *arm.model.gloves.deltas):
            v[key] = np.vstack((v[key], sample(v[key])))
        v["points"] = np.vstack((piece.points, base_points - 0.0007 * outward))
        v["outer"] = np.vstack((v["outer"], outer))
        v["normal"] = np.vstack((v["normal"], normals(outer, grid)))
