"""Padded one-piece costumes, with a closed base inside the oversized heads and mitts."""

import numpy as np

from complexion import fade
from dresses.shell import loops, packed, unit
from gltf import normals
from layers_mesh import relax

from .fabric import ACCENT, BAND, LACE, SEQUIN, STITCH, Suit
from .plush import GOLD, INK, PLUSH, Plush, cap


def coverall(block, cut):
    """Add padding away from the inner thighs, then smooth the shell and all its morphs."""
    model = block.model
    ids, index = np.unique(block.helper, return_inverse=True)
    faces = index.reshape(-1, 3)
    values = packed(model.points, model.deltas, model.weights)[ids]
    x, y = values[:, :2].T
    space = fade(0.005, 0.083, abs(x) + np.maximum(0, y - block.hip + 0.076))
    ankle = fade(0.098, 0.188, y)
    ease = 0.032 + 0.009 * np.exp(-((y - block.waist) / 0.195)**2)
    if cut == 17:
        ease += 0.040 * np.exp(-((y - block.waist) / 0.238)**2) * fade(0.28, 0.17, abs(x))
    padding = ease * (0.18 + 0.82 * space) * ankle
    outward = relax(normals(values[:, :3], faces), faces, 12)
    values[:, :3] += outward * padding[:, None]
    values = relax(values, faces, 10)
    shell = Suit()
    shell.add(values)
    shell.panel(faces, SEQUIN if cut == 19 else 0)
    for rim in loops(faces):
        cap(shell, rim[::-1], values[rim].mean(axis=0), PLUSH)
    return shell


class Boot(Plush):
    def skin(self, points):
        """Keep the back of the boot on the heel and transfer the toe onto the ball."""
        values = super().skin(points)
        toe = "ball_" + self.bone[-1]
        share = fade(self.model.joints[toe][2] + 0.068, self.model.joints[toe][2] - 0.017, points[:, 2])
        values[:, 15:] *= 1 - share[:, None]
        values[:, 15 + list(self.model.joints).index(toe)] = share
        return values


def feet(shell, model, cut, side):
    """Rest the broad soft sole level with the original shoe sole."""
    bone = "foot_" + side
    boot = Boot(shell, model, bone, (0, -model.joints[bone][1], -0.066))
    shoe = PLUSH if cut == 17 else INK if cut == 18 else GOLD
    profile = [(0, 0, 0, 0.083, 0.143), (0, 0.014, 0, 0.092, 0.157),
               (0, 0.042, 0, 0.095, 0.161), (0, 0.085, 0.004, 0.091, 0.154),
               (0, 0.117, 0.024, 0.080, 0.128), (0, 0.141, 0.055, 0.069, 0.083),
               (0, 0.159, 0.057, 0.070, 0.080), (0, 0.170, 0.058, 0.061, 0.068)]
    sparkle = GOLD + SEQUIN if cut == 19 else shoe
    boot.loft(profile, [INK, shoe, sparkle, sparkle, shoe, LACE, BAND], 16)
    if cut == 17:
        for i in (-1, 0, 1):
            boot.oval([i * 0.052, 0.064, -0.130 + 0.022 * abs(i)], [0.038, 0.048, 0.048], ACCENT, 8, 5)
    elif cut == 18:
        boot.cord([[0, 0.028, -0.161], [0, 0.063, -0.161], [0, 0.097, -0.143]],
                  0.005, ACCENT, 5)


def mitten(shell, model, cut, side):
    """Align the cuff and rounded mitt with the first knuckles in the bind pose."""
    hand = Plush(shell, model, "hand_" + side)
    centre = model.joints["middle_01_" + side] - hand.origin
    axis = unit(centre)
    across = model.joints["index_01_" + side] - model.joints["pinky_01_" + side]
    across = unit(across - axis * np.dot(across, axis))
    tip = PLUSH if cut == 17 else INK if cut == 18 else GOLD
    path = np.outer([-0.054, -0.022, 0.004, 0.042, 0.090, 0.129, 0.159, 0.171], axis)
    sparkle = GOLD + SEQUIN if cut == 19 else tip
    hand.cord(path, [0.043, 0.066, 0.068, 0.064, 0.079, 0.071, 0.048, 0.014],
              [PLUSH, STITCH, BAND, tip, sparkle, sparkle, tip], 12)
    if cut == 17:
        hand.oval(0.080 * axis + 0.063 * across, [0.040, 0.045, 0.041], PLUSH, 8, 5)
        for i in (-1, 0, 1):
            hand.oval((0.161 - 0.014 * abs(i)) * axis + 0.043 * i * across,
                      [0.031, 0.033, 0.037], ACCENT, 8, 5)
    elif cut == 18:
        hand.cord(np.outer([0.104, 0.158, 0.172], axis), [0.005, 0.007, 0.003], GOLD, 5)


def limbs(shell, model, cut):
    """Close each leg and sleeve with the animal’s own paws or hooves."""
    for side in ("l", "r"):
        feet(shell, model, cut, side)
        mitten(shell, model, cut, side)
