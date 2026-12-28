"""Sweep a stethoscope around the fitted coat collar and transfer the local cloth deformation."""

from types import SimpleNamespace

import numpy as np
from scipy.spatial import cKDTree

from salon.geometry import spline
from salon.mesh import Groom


class Stethoscope:
    def __init__(self, body):
        self.short = body == "female"
        self.tubes = Groom(None, seed=0)
        self.samples, self.palette = [], []

    def path(self, knots, count):
        """Trace the measured lapel depths of the two cuts, from the collar to the breast pocket."""
        x, drop, deep, shallow = np.array(knots).T
        if self.short:
            x = x*.90
            drop = drop + np.interp(drop, [65, 155], [23, 0])
        neck = 1536 if self.short else 1620
        return spline(np.column_stack((x, neck-drop, -shallow if self.short else -deep)), np.linspace(0, 1, count))

    def pipe(self, path, radius, color, sides=8):
        """Take one skin sample per ring to keep the cross section circular through morphs."""
        self.tubes.rope(path, radius, sides)
        self.samples.append(np.repeat(path, sides+1, axis=0))
        self.palette.extend([color] * len(path) * (sides+1))

    def shape(self):
        hose = self.path([
            (112, 166, 149, 133), (112, 127, 124, 121), (110, 82, 91, 87),
            (111, 53, 56, 49), (113, 41, 5, 5), (105, 42, -37, -37),
            (65, 43, -62, -60), (0, 40, -74, -70), (-65, 43, -62, -60),
            (-105, 42, -37, -37), (-113, 41, 5, 5), (-108, 53, 56, 49),
            (-98, 82, 94, 92), (-82, 122, 133, 129), (-62, 165, 156, 146),
            (-48, 225, 175, 170), (-48, 280, 188, 192), (-57, 338, 199, 205),
            (-74, 368, 201, 207), (-94, 381, 201, 207),
        ], 78)
        self.pipe(hose, 5.2, 0)
        for side in (-1, 1):
            fork = self.path([(112, 166, 149, 133), (112+12*side, 184, 155, 140),
                              (112+27*side, 204, 160, 150), (112+32*side, 245, 174, 170),
                              (112+27*side, 257, 177, 174), (112+14*side, 258, 178, 176)], 25)
            self.pipe(fork[:9], 4.7, 0)
            self.pipe(fork[8:], 3.6, 1)
            self.pipe(fork[20:], [4, 6, 6, 5, .2], 0)
        tip = hose[-1]
        self.pipe(hose[-5:], 5.4, 1)
        for color, offsets, radii in [(0, [-4, 0, 5], [12, 22, 23]), (1, [5, 9, 10], [23, 23, 18]),
                                      (0, [10, 11], [18, 15]), (2, [11, 12], [15, .1])]:
            rings = tip - np.outer(offsets, [0, 0, 1])
            self.pipe(rings, radii, color, 24)

    def export(self, pack, coat, weights, targets):
        self.shape()
        faces, points, normals, *_ = (np.concatenate(part) for part in zip(*self.tubes.parts))
        shades = (40 + 64*np.asarray(self.palette)) / 1536
        mesh = SimpleNamespace(normals=normals, triangles=np.stack((faces, faces), -1),
                               uv=np.column_stack((shades, np.full(len(shades), 742/768))))
        distance, indices = cKDTree(coat * 1000).query(np.vstack(self.samples), k=6)
        influence = (5 + distance)**-3
        influence /= influence.sum(axis=1, keepdims=True)

        def sample(values):
            return np.einsum("ni,nij->nj", influence, values[indices])

        deltas = {key: sample(change) for key, change in targets.items()}
        pack.part("dutyScope", mesh, points*.001, sample(weights), "duty-9.jpg", targets=deltas, visible=False)
