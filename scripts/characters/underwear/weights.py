"""Transfer motion smoothly from the pelvis to the two legs of the fitted helper."""

import numpy as np

from complexion import fade


def blend(weights, joints, strength, **shares):
    """Keep the original influences outside each fitted region, including both join rings."""
    weights *= 1 - strength[:, None]
    for bone, fraction in shares.items():
        weights[:, joints.index(bone)] += strength * fraction


def stride(piece, block, points=None, *, waist=(0.130, 0.090)):
    """Keep the torso weights above the waist transition and share the lower panel between thighs.

    Loose garments pass their outer points, as their cloth hangs lower than the helper."""
    x, y, z = (piece.points if points is None else points).T
    height = y - block.hip
    weights = piece.values["weights"]
    joints = list(block.model.joints)
    centre = fade(0.150, 0, abs(x)) * fade(-0.260, -0.100, height)
    thigh = fade(0.100, -0.260, height) * (1 - 0.35 * centre)
    side = fade(-0.110, 0.110, x)
    spine = 0.70 * fade(0, 0.110, height) * (1 - thigh)
    strength = fade(*waist, height) * fade(-0.313, -0.230, height)
    blend(weights, joints, strength, pelvis=1 - spine - thigh, spine_01=spine,
          thigh_l=thigh * (1 - side), thigh_r=thigh * side)

    _, knee, depth = block.model.joints["calf_r"]
    bend = fade(0.170, -0.170, y - knee)
    strength = fade(0.170, 0.081, abs(y - knee)) * fade(-0.030, 0.015, z - depth)
    blend(weights, joints, strength, thigh_l=(1 - bend) * (x < 0), calf_l=bend * (x < 0),
          thigh_r=(1 - bend) * (x >= 0), calf_r=bend * (x >= 0))
