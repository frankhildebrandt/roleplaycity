"""Check the closed boxing shell against the fingers of the shipped adult rigs."""

from itertools import product
import subprocess

import numpy as np
from scipy.spatial.transform import Rotation

from tattoo_layers import Part
from wardrobe_assets import ASSETS, Library


def fist():
    """Read the actual curl of every joint from the in-game gesture, in Pose::rotate order."""
    sample = """
        local Hands = require("games.linden.character.animation.hands")
        local pose = {rotate = function(_, ...) print(...) end}
        Hands.apply(pose, "l", -1, Hands.fist)
        Hands.apply(pose, "r", 1, Hands.fist)
    """
    lines = subprocess.check_output(["luajit", "-e", sample], cwd=ASSETS.parents[1], text=True)
    turns = {}
    for line in lines.splitlines():
        name, pitch, yaw, roll = line.split()
        angles = [float(roll), float(pitch), float(yaw)]
        turns[name] = Rotation.from_euler("zxy", angles).as_matrix().T
    assert len(turns) == 30
    return turns


def curl(rig, turns):
    """Compose the three rotations of each finger around its bind-pose pivots."""
    frames = {}
    for name, turn in turns.items():
        bone, link, side = name.split("_")
        parent = f"{bone}_0{int(link)-1}_{side}"
        origin, prior = frames.get(parent, (0, np.eye(3)))
        pivot = -rig.bind[rig.joints.index(name), 12:15]
        frames[name] = origin + (pivot - pivot @ turn) @ prior, turn @ prior
    return frames


def fingers(rig, skin, side, frames):
    """Include the heel of the palm once the hand carries most of that skin vertex."""
    bones = [rig.joints.index(key) for key in (*frames, "hand_" + side) if key.endswith("_" + side)]
    names, weights = skin.keys[:, 3:7].astype(int), skin.keys[:, 7:11]
    select = (np.isin(names, bones) * weights).sum(axis=1) > 0.45
    keys = names[select]
    offsets = {}
    for name, (origin, rotation) in frames.items():
        amount = (weights[select] * (keys == rig.joints.index(name))).sum(axis=1)
        if amount.any():
            offsets[name] = amount[:, None], origin, rotation - np.eye(3)
    assert sum(name.endswith("_" + side) for name in offsets) == 15

    def pose(points):
        rest = points[select]
        return rest + sum(weight * (rest @ turn + origin) for weight, origin, turn in offsets.values())

    return pose


def winding(points, triangles):
    """Count signed +Z crossings so overlap between the sewn thumb and the cushion stays inside."""
    a, b, c = triangles.transpose(1, 0, 2)
    lo, hi = triangles[:, :, :2].min(axis=1), triangles[:, :, :2].max(axis=1)
    cells = np.floor(points[:, :2] / 0.012).astype(int)
    ids = cells[:, 0] + cells[:, 1]*128
    order = np.argsort(ids)
    inside = np.zeros(len(points), int)
    for indices in np.split(order, np.flatnonzero(np.diff(ids[order])) + 1):
        corner = cells[indices[0]] * 0.012
        hit = ((lo <= corner+0.012) & (hi >= corner)).all(axis=1)
        p, u, v = a[hit], b[hit] - a[hit], c[hit] - a[hit]
        cross = u[:, 0]*v[:, 1] - u[:, 1]*v[:, 0]
        cross[abs(cross) < 1e-14] = np.nan
        x, y, z = np.moveaxis(points[indices, None] - p, 2, 0)
        s = (x*v[:, 1] - y*v[:, 0]) / cross
        t = (y*u[:, 0] - x*u[:, 1]) / cross
        visible = (s >= 0) & (t >= 0) & (s+t <= 1) & (z < s*u[:, 2]+t*v[:, 2])
        inside[indices] = np.where(visible, np.sign(cross), 0).sum(axis=1)
    return inside


def check(body, turns):
    rig, pack = Library(body), Library("armwear-faustwerk-" + body)
    skin, frames = Part(rig, "skin"), curl(rig, turns)
    count = 0
    for side in ("r", "l"):
        pose = fingers(rig, skin, side, frames)
        glove = Part(pack, "boxGlove" + side.upper())
        for build, fitness in product((0, 1, 2), (0, 1, 2)):
            def shaped(piece):
                points = piece.points.astype(float)
                if build:
                    points += piece.offsets[build - 1]
                if fitness:
                    points += piece.offsets[fitness + 1]
                return points

            points = pose(shaped(skin))
            covered = winding(points, shaped(glove)[glove.faces]) > 0
            assert covered.all(), (body, side, build, fitness, points[~covered][:4])
            count += len(points)
    return count


if __name__ == "__main__":
    turns = fist()
    samples = sum(check(body, turns) for body in ("male", "female"))
    print(f"PASS boxing | {samples} skin samples inside the padding, two hands on both rigs, nine shapes")
