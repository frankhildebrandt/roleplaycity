"""Fit the original CC0 shoes03 with either sewn-in or separate socks."""

import numpy as np

from complexion import fade
from footwear.arch import Arch
from footwear.rig import influences


def soles(mesh, points):
    """Follow the sole UV islands to separate leather uppers from the rubber and heel."""
    faces, uv = mesh.triangles.transpose(2, 0, 1)
    dark = np.zeros(len(mesh.uv), dtype=bool)
    dark[uv[points[faces, 1] < 0.015]] = True
    while True:
        connected = uv[dark[uv].any(axis=1)]
        if dark[connected].all():
            return dark
        dark[connected] = True


def level(points, ankle, ball):
    """Level the block heel and flatten the slightly rounded tread at both contacts."""
    _, y, z = points.T
    heel = ankle + 0.052
    lift = y[z > heel - 0.006].min() * np.clip((z - ball) / (heel - ball), 0, 1)
    y[:] = np.maximum(0, y - lift * fade(0.10, 0.042, y))
    tread = 0.0015 + 0.002 * fade(ankle + 0.025, heel, z)
    y[:] = np.maximum(0, y - tread * fade(0.014, 0.004, y))


class Classic(Arch):
    def __init__(self, joints, mesh, points):
        self.points = points.copy()
        ankle, ball = joints["foot_r"][2], joints["ball_r"][2]
        level(self.points, ankle, ball)
        self.rubber = soles(mesh, self.points)
        faces, uv = mesh.triangles.transpose(2, 0, 1)
        v = mesh.uv[uv, 1]
        assert ((v.max(axis=1) < 0.198) | (v.min(axis=1) > 0.198)).all()
        self.leather = v[:, 0] > 0.198
        self.tuck(joints, np.unique(faces[~self.leather]))
        tread = self.points[np.unique(faces[self.rubber[uv]])]

        def bed(at):
            """Measure the upper edge of the rubber at each support."""
            return tread[abs(tread[:, 2] - at) < 0.010, 1].max()

        back = ankle + 0.020
        super().__init__(joints, bed(back), bed(ball), back - ball)

    def tuck(self, joints, socks):
        """Narrow just the sewn-in sock under the trousers, leaving the leather unchanged."""
        for side in ("l", "r"):
            ankle = joints["foot_" + side]
            ids = socks[self.points[socks, 0] * ankle[0] > 0]
            amount = np.clip((self.points[ids, 1:2] - 0.092) / 0.058, 0, 1)
            self.points[ids] += (ankle - self.points[ids]) * amount * [0.46, 0, 0.46]

    def bind(self):
        """Keep the collar close to the shin and the toe box flexible under both sock variants."""
        x, y, z = self.points.T
        ankle, ball = self.ankle[1], self.ball[1]
        bend = fade(ball + 0.046, ball + 0.001, z)
        calf = fade(0.078, 0.154, y) * fade(ball + 0.045, ankle, z)
        weights = influences(self.bones, x, bend, calf)
        target = self.points.copy()
        follow = fade(0.137, 0.055, y)
        target[:, 1] -= self.rise * follow
        target[:, 2] += (self.retreat + fade(ankle, ball, z) * self.shortening) * follow
        return self.unpose(target, weights), weights


def shoes(model):
    """Remove the integrated socks for the independently selectable ankle layers."""
    mesh = model.shoes
    classic = Classic(model.joints, mesh, mesh.positions)
    mesh.triangles = mesh.triangles[classic.leather]
    mesh.uv_detail = np.column_stack((classic.rubber, np.zeros(len(mesh.uv))))
    points, weights = classic.bind()
    model.library.part("footwear", mesh, points, weights, "shoes03.jpg", visible=False)
