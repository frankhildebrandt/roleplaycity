"""Fit the original one-piece outfits, their separate cuts and the duty uniforms to the same rig."""

import numpy as np

from complexion import fade
from garments_fit import WAIST

# The T-shirt and the shirt under the bib end above the elbow.
SHORT = (4, 7)


def legs(points):
    """Measure the last row of each trouser leg. Keep narrow cuffs over the shoe."""
    x, y, _ = points.T
    up = y - y.min()
    width = np.ptp(abs(x[up < 0.042])) * 0.5
    length = np.clip(width - 0.035, 0, 0.038)
    down = np.zeros_like(points)
    down[:, 1] = -0.40 * length * fade(0.115 + 2 * length, 0.008, up)
    return down


def upper_arm(joints):
    """Return the shoulder pivot and the vector to the elbow. The left arm is mirrored."""
    shoulder = joints["upperarm_r"]
    return shoulder, joints["lowerarm_r"] - shoulder


def arm_reach(points, joints):
    """Measure how far a point lies along either upper arm, 0 at the shoulder and 1 at the elbow."""
    shoulder, axis = upper_arm(joints)
    offset = points.copy()
    offset[:, 0] = abs(offset[:, 0])
    return (offset - shoulder) @ axis / (axis @ axis)


def short_sleeves(points, joints):
    """Hang a loose T-shirt cuff along the upper arm. Its trim shares the same axial coordinate."""
    shoulder, axis = upper_arm(joints)
    x = points[:, 0]
    reach = fade(0.36, 0.69, arm_reach(points, joints)) * fade(shoulder[0] + 0.025, shoulder[0] + 0.070, abs(x))
    fall = (0.0045 * reach)[:, None] * axis / np.linalg.norm(axis)
    fall[:, 0] *= np.sign(x)
    return fall


def upper(number, points, joints, body, *, attached=False):
    """Keep the sewn waist of the shirt and bib in place when wearing the original matching set."""
    down = short_sleeves(points, joints) if number in SHORT else np.zeros_like(points)
    if attached and number in (1, 7):
        return down
    x, y, z = points.T
    height = y - joints["pelvis"][1]
    width = WAIST[body][1]
    room = np.hypot(x / width, (z + 0.025) / 0.136) - 0.93
    loose = fade(0.157, -0.035, height) * fade(0.243, 0.201, abs(x))
    down[:, 1] -= loose * np.clip(0.060 * room, 0, 0.017)
    return down
