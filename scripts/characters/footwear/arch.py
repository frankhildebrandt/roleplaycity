"""Match each last to the fixed length of the ankle-to-ball segment."""

from math import asin, cos, sin

import numpy as np


class Arch:
    def __init__(self, joints, heel, thickness, span):
        self.bones = list(joints)
        self.ankle = joints["foot_r"][1:]
        self.ball = joints["ball_r"][1:]
        drop, reach = self.ankle - self.ball
        self.thickness = thickness
        self.pitch = asin((heel - thickness) / span)
        self.s, self.c = sin(self.pitch), cos(self.pitch)
        self.rise = thickness + reach * self.s - drop * (1 - self.c)
        self.retreat = drop * self.s
        self.shortening = reach * (1 - self.c)

    def unpose(self, target, influence):
        """Invert the weighted ankle rotation and toe counter-rotation of the resting pose."""
        bones = self.bones
        foot = influence[:, [bones.index("foot_l"), bones.index("foot_r")]].sum(axis=1)
        toe = influence[:, [bones.index("ball_l"), bones.index("ball_r")]].sum(axis=1)
        dy, dz = (target[:, 1:] - self.ankle).T
        dy += toe * (self.rise - self.thickness)
        dz -= toe * (self.retreat + self.shortening)
        c, s = 1 - foot * (1 - self.c), foot * self.s
        norm = c*c + s*s
        result = target.copy()
        result[:, 1] = self.ankle[0] + (c*dy - s*dz) / norm
        result[:, 2] = self.ankle[1] + (s*dy + c*dz) / norm
        return result

    def profile(self, points):
        """Measure the rear contact and sample the lower envelope as the toe rolls forward."""
        heel = points[points[:, 1] == 0, 2].max() - self.ankle[1] + self.retreat
        _, y, z = points.T
        edge = {}
        for slope in (0.005, 0.06, 0.12, 0.22, 0.40, 0.60):
            i = np.argmin(y + slope * z)
            edge[i] = self.ball[1] - z[i], y[i]
        _, (tip, spring) = edge.popitem()
        return heel, tip, spring, self.thickness, self.pitch, self.rise, *np.ravel(list(edge.values()))
