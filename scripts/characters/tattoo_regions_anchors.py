"""Anatomical landmarks in the exported bind pose. All distances are in millimetres."""

from typing import NamedTuple

import numpy as np

UP = np.array([0, 1, 0])
RIGHT = np.array([1, 0, 0])
FRONT = np.array([0, 0, -1])


class Region(NamedTuple):
    name: str
    origin: np.ndarray
    outward: np.ndarray
    up: np.ndarray
    size: float
    travel: np.ndarray


def unit(v):
    return v / np.linalg.norm(v, axis=-1, keepdims=True)


def regions(model):
    """Cast from within each body part. Mirror the landmarks, never the artwork."""
    joints = {name: 1000 * p for name, p in model.joints.items()}
    eye = joints["eye_r"][1]
    pelvis = joints["pelvis"][1]
    scale = 1 if model.gender == "male" else 0.91

    def single(name, origin, outward, size, dx, dy):
        return Region(name, np.array(origin), outward, UP, size, np.array([dx, dy]))

    def pair(name, origin, outward, size, dx, dy, up=UP):
        for side, sign in (("links", -1), ("rechts", 1)):
            mirror = np.array([sign, 1, 1])
            yield Region(name.format(side), mirror * origin, mirror * outward, mirror * up,
                         size * scale, np.array([dx, dy]) * scale)

    yield single("Stirn", [0, eye + 50, -60], FRONT, 55, 37, 24)
    yield from pair("Schläfe {}", [0, eye + 18, -60], RIGHT + 0.6 * FRONT, 37, 19, 26)
    yield from pair("Wange {}", [0, eye - 38, -60], FRONT + 0.54 * RIGHT, 41, 18, 19)
    yield single("Hinterkopf", [0, eye, -60], -FRONT, 107, 60, 59)
    yield single("Hals vorn", [0, eye - 158, -40], FRONT, 68 * scale, 37, 29)
    yield from pair("Hals {}", [0, eye - 139, -40], RIGHT + 0.24 * FRONT, 62, 33, 25)
    yield single("Nacken", [0, eye - 133, -30], -FRONT, 81 * scale, 44, 38)

    shoulder = joints["upperarm_r"]
    yield single("Brustmitte", [0, shoulder[1] + 18, -30], FRONT, 106 * scale, 65, 81)
    yield from pair("Brust {}", [52 * scale, shoulder[1] + 23, -30], FRONT, 69, 48, 77)
    yield from pair("Schulter {}", shoulder, RIGHT + 0.40 * UP + 0.33 * FRONT, 106, 52, 50)
    yield single("Oberer Rücken", [0, shoulder[1] - 66, -30], -FRONT, 199 * scale, 83, 94)
    yield from pair("Schulterblatt {}", [61 * scale, shoulder[1] - 57, -30], -FRONT, 88, 65, 67)
    yield single("Unterer Rücken", [0, pelvis + 164, -30], -FRONT, 166 * scale, 85, 84)
    yield single("Bauch", [0, pelvis + 155, -30], FRONT, 174 * scale, 75, 84)
    yield from pair("Flanke {}", [0, pelvis + 185, -30], RIGHT + 0.20 * FRONT, 124, 75, 93)
    yield from pair("Hüfte {}", [0, pelvis + 105, -30], RIGHT, 80, 65, 78)

    elbow, wrist = joints["lowerarm_r"], joints["hand_r"]
    upper, lower = shoulder - elbow, elbow - wrist
    outside = unit(np.cross(upper, lower))
    for limb, axis, end, size in (("Oberarm", upper, elbow, 109), ("Unterarm", lower, wrist, 99)):
        front = np.cross(unit(axis), outside)
        centre = end + 0.5 * axis
        yield from pair(limb + " {} außen", centre, outside + 0.22 * front, size, 61, 76, axis)
        yield from pair(limb + " {} innen", centre, front - 0.90 * outside, size, 61, 76, axis)
    yield from pair("Handgelenk {}", wrist + 0.12 * lower, outside, 59, 44, 33, lower)
    hand = wrist - joints["middle_01_r"]
    back = np.cross(joints["index_01_r"] - joints["pinky_01_r"], hand)
    yield from pair("Handrücken {}", wrist - 0.53 * hand, back, 58, 20, 25, hand)

    hip, knee = joints["thigh_r"], joints["calf_r"]
    ankle, toes = joints["foot_r"], joints["ball_r"]
    thigh = knee + 0.30 * (hip - knee)
    calf = ankle + 0.56 * (knee - ankle)
    yield from pair("Oberschenkel {} vorn", thigh, FRONT, 158, 111, 150, hip - knee)
    yield from pair("Oberschenkel {} hinten", thigh, -FRONT, 158, 111, 150, hip - knee)
    yield from pair("Schienbein {}", calf, FRONT, 119, 87, 144, knee - ankle)
    yield from pair("Wade {}", calf, -FRONT, 119, 87, 144, knee - ankle)
    yield from pair("Knöchel {}", ankle + 44 * UP, RIGHT, 69, 49, 45, knee - ankle)
    yield from pair("Fußrücken {}", 0.36 * ankle + 0.64 * toes - 14 * UP, UP, 76, 27, 38, -FRONT)
