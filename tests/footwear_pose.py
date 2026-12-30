"""Reconstruct the exported shoe geometry in the standing pose without a renderer."""

import re

import numpy as np

from wardrobe_assets import ASSETS


OVERKNEES = {*range(58, 68), 148}
PACKS = {
    "footwear": range(2, 32), "footwear-extra": range(32, 48),
    "footwear-harbour": range(48, 58), "footwear-overknees": sorted(OVERKNEES),
    "footwear-elegance": range(68, 83), "footwear-platforms": range(83, 98),
    "footwear-track": range(98, 116), "footwear-salon": range(116, 132), "footwear-breeze": range(132, 148),
    "footwear-quarter": range(149, 155), "footwear-service": range(155, 158),
    "footwear-kaje": range(158, 165), "footwear-docklauf": range(165, 193),
    "footwear-klint-city": range(193, 207), "footwear-klint-night": range(207, 221),
    "footwear-klint-day": range(221, 239), "footwear-klint-studio": range(239, 257), "footwear-boardwalk": (257,),
    "footwear-plush": (258,),
}
OPEN = {*range(21, 33), 34, *range(42, 48), *range(68, 83), 89, 90, 91, 92, 94, 95, 97,
        120, *range(122, 128), 130, *range(132, 148), 155, 162, 164, 168, 185, 187, 188, 191,
        195, 200, 201, 203, 204, 205, 206, 208, 222, 224, 234, 241, 242, *range(245, 252), 253, 255, 257}


def profiles(body):
    """Read the millimetre measurements for the same fixed IDs as the wardrobe."""
    file = ASSETS.parents[1] / "games/linden/character/animation/lasts.lua"
    block = file.read_text().split("{ -- " + body, 1)[1].split("\n    },", 1)[0]
    return {int(i): np.fromstring(row, sep=",") / 1000 for i, row in re.findall(r"\[(\d+)\] = \{([^}]+)", block)}


def standing(lib, name, profile):
    """Skin the bind mesh with the resting foot pitch and an equal opposite ball rotation."""
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    points = lib.read(attrs["POSITION"]).reshape(-1, 3).astype(float)
    bones = lib.read(attrs["JOINTS_0"]).reshape(-1, 4)
    weights = lib.read(attrs["WEIGHTS_0"]).reshape(-1, 4)
    ankle, ball = -lib.bind[[lib.joints.index(j + "_r") for j in ("foot", "ball")], 12:15].astype(float)
    _, _, _, thickness, pitch, rise = profile[:6]
    c, s = np.cos(pitch), np.sin(pitch)
    delta = np.array([[0, 0, 0], [0, c - 1, -s], [0, s, c - 1]])
    shift = (ball - ankle) @ delta
    for joint, offset in (("foot", (points - ankle) @ delta), ("ball", shift)):
        ids = [lib.joints.index(joint + "_" + side) for side in "lr"]
        points += (weights * np.isin(bones, ids)).sum(axis=1, keepdims=True) * offset
    points[:, 1] += rise
    ball += shift
    ball[1] += rise
    ankle[1] += rise
    assert abs(ball[1] + lib.bind[lib.joints.index("ball_r"), 13] - thickness) < 1e-6
    return points, ankle, ball
