"""Check exported straps in motion and both high cuffs inside tight leggings."""

from pathlib import Path
import sys

import numpy as np

from breeze_shoes import attached
from footwear import Shoe, breeze
from footwear_clearance import covered
from footwear_fit import read
from stockings_fit import shape
from underwear_assets import SHAPES
from wardrobe_assets import ASSETS, Library


def flex(lib, data, bone, angle):
    """Apply a bend about the ankle or ball to the exported right shoe."""
    points = data["POSITION"].astype(float)
    joint = lib.joints.index(bone)
    pivot = -lib.bind[joint, 12:15]
    moving = np.isin(data["JOINTS_0"], (joint, lib.joints.index("ball_r")))
    weight = (data["WEIGHTS_0"] * moving).sum(axis=1, keepdims=True)
    c, s = np.cos(angle), np.sin(angle)
    delta = np.array([[0, 0, 0], [0, c - 1, s], [0, -s, c - 1]])
    return points + weight * ((points - pivot) @ delta)


def hem(lib, leggings, cut, shoe):
    """Sample each tucked ankle strap and sock cuff under the existing running tights."""
    origin = -lib.bind[lib.joints.index("foot_r"), 12:15].copy()
    origin[1] = 0
    origin[2] += 0.009
    levels = np.arange(leggings[0][:, 1].min() + 0.004, 0.19, 0.004)
    sock = lib.garment(f"shoeFeet{cut}Sock")
    for build, fitness in SHAPES:
        def shin(item, tucked=False):
            points = shape(item, build, fitness)
            if tucked:
                points += item[2]["tucked"]
            faces = item[1]
            y = points[faces, 1]
            use = (points[faces[:, 0], 0] > 0) & (y.max(axis=1) > levels[0]) & (y.min(axis=1) < levels[-1])
            return points[faces[use]] - origin

        under = np.vstack((shin(shoe, True), shin(sock, True)))
        covered(shin(leggings), under, levels, (cut, build, fitness))


def check(body, directory):
    """Match the baker's patch order to the triangles of the mirrored pair."""
    lib = Library(directory.resolve() / f"footwear-breeze-{body}")
    leggings = Library("bottoms-" + body).garment("bottom5")
    for cut in breeze.CUTS:
        shoe = Shoe()
        breeze.build(shoe, cut)
        ends = np.cumsum([len(faces) for _, _, faces in shoe.patches])
        data, faces, offsets = read(lib, f"shoe{cut}")
        for suffix in ("", "Sock"):
            read(lib, f"shoeFeet{cut}{suffix}")
        right = faces[data["POSITION"][faces[:, 0], 0] > 0]
        assert len(right) == ends[-1], cut
        for bone, angle in (("foot_r", -0.60), ("foot_r", 0.42), ("ball_r", 0.72)):
            xyz = flex(lib, data, bone, angle) * 1000
            attached(np.split(xyz[right], ends[:-1]), (body, cut, bone, angle))
        if shoe.shaft:
            hem(lib, leggings, cut, (data["POSITION"], faces, offsets))
    print(f"PASS {body} | 16 sandals at 3 bends, both high cuffs under leggings on {len(SHAPES)} shapes")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig, Path(sys.argv[1]) if len(sys.argv) > 1 else ASSETS)
