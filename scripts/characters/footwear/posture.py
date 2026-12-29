"""Fit the pitched last to the fixed ankle-to-ball bone of each adult rig."""

import numpy as np

from complexion import fade

from .arch import Arch
from .overknees_parts.fitting import fit_leg, instep_roll
from .rig import weights


HEEL, BALL = 44, 190


class Posture(Arch):
    def __init__(self, fit, shoe):
        self.fit = fit
        self.shoe = shoe
        span = (BALL - HEEL) * abs(fit.scale[2])
        super().__init__(fit.model.joints, shoe.bed(HEEL) * fit.scale[1], shoe.bed(BALL) * fit.scale[1], span)

    def place(self, points):
        """Shorten the arch in projection and let the shin keep its original seam."""
        _, height, depth = self.fit.local(points).T
        bed = self.shoe.bed(depth)
        follow = fade(166, np.maximum(55, bed + 3), height)
        target = points.copy()
        target[:, 1] -= self.rise * follow
        instep = 0.135 - 1.5 * self.shortening * fade(80, 148, depth)
        leg = fade(instep, bed * self.fit.scale[1] - self.rise + 0.004, target[:, 1])
        if self.shoe.overknee:
            leg = instep_roll(self.shoe, height, depth, bed, leg)
        target[:, 2] += leg * (self.retreat + fade(68, BALL, depth) * self.shortening)
        return target

    def bind(self, points, skin=None):
        """Undo the resting ankle rotation and toe counter-rotation before GPU skinning."""
        target = self.place(points)
        influence = weights(self.fit, points, self.shoe.heel, skin)
        result = self.unpose(target, influence)
        high = points[:, 1] > 0.175
        result[high] = points[high]
        if self.shoe.overknee and skin is None:
            fit_leg(self.fit, result, influence)
        return result, influence
