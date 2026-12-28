"""Fit the pitched last to the fixed ankle-to-ball bone of each adult rig."""

from math import asin, cos, sin

import numpy as np

from complexion import fade

from .rig import weights


HEEL, BALL = 44, 190


class Posture:
    def __init__(self, fit, shoe):
        self.fit = fit
        self.shoe = shoe
        self.ankle = fit.ankle[1:]
        self.ball = fit.model.joints["ball_r"][1:]
        drop, reach = self.ankle - self.ball
        self.thickness = shoe.bed(BALL) * fit.scale[1]
        span = (BALL - HEEL) * abs(fit.scale[2])
        self.pitch = asin((shoe.bed(HEEL) * fit.scale[1] - self.thickness) / span)
        self.s, self.c = sin(self.pitch), cos(self.pitch)
        self.rise = self.thickness + reach * self.s - drop * (1 - self.c)
        self.retreat = drop * self.s
        self.shortening = reach * (1 - self.c)

    def place(self, points):
        """Shorten the arch in projection and let the shin keep its original seam."""
        _, height, depth = self.fit.local(points).T
        bed = self.shoe.bed(depth)
        follow = fade(166, np.maximum(55, bed + 3), height)
        target = points.copy()
        target[:, 1] -= self.rise * follow
        instep = 0.135 - 1.5 * self.shortening * fade(80, 148, depth)
        leg = fade(instep, bed * self.fit.scale[1] - self.rise + 0.004, target[:, 1])
        target[:, 2] += leg * (self.retreat + fade(68, BALL, depth) * self.shortening)
        return target

    def bind(self, points, skin=None):
        """Undo the resting ankle rotation and toe counter-rotation before GPU skinning."""
        target = self.place(points)
        influence = weights(self.fit, points, self.shoe.heel, skin)
        bones = list(self.fit.model.joints)
        foot = influence[:, [bones.index("foot_l"), bones.index("foot_r")]].sum(axis=1)
        toe = influence[:, [bones.index("ball_l"), bones.index("ball_r")]].sum(axis=1)
        dy, dz = (target[:, 1:] - self.ankle).T
        dy += toe * (self.rise - self.thickness)
        dz -= toe * (self.retreat + self.shortening)
        c, s = 1 - foot * (1 - self.c), foot * self.s
        norm = c*c + s*s
        result = points.copy()
        result[:, 1] = self.ankle[0] + (c*dy - s*dz) / norm
        result[:, 2] = self.ankle[1] + (s*dy + c*dz) / norm
        high = points[:, 1] > 0.175
        result[high] = points[high]
        return result, influence

    def profile(self, local):
        """Measure the rear contact, toe bevel and arch of the finished pair in millimetres."""
        points = self.fit.world(local, 1)
        heel = points[points[:, 1] == 0, 2].max() - self.ankle[1] + self.retreat
        tread = points[points[:, 1] <= 7 * self.fit.scale[1] + 1e-6]
        _, spring, z = tread[tread[:, 2].argmin()]
        return heel, self.ball[1] - z, spring, self.thickness, self.pitch, self.rise
