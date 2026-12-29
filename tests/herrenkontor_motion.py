"""Exercise every moving Hansekontor layer with matrices from the actual game."""

from io import BytesIO
from pathlib import Path
import subprocess
import sys

import numpy as np

from herrenkontor_fit import TUCKED
from kaje_motion import flex, vertices
from underwear_waist import outside, section
from wardrobe_assets import Library


def seated(lib, rig, bones, frame):
    """Keep the trouser band under loose hems and outside tucked tails when the thighs rise."""
    pelvis = -lib.bind[lib.joints.index("pelvis"), 12:15]
    pivot = np.r_[pelvis, 1] @ frame.reshape(-1, 4, 3)[bones.index("pelvis")]

    def band(pack, name, fit=None):
        points, faces, weighted = vertices(pack, name, bones, fit)
        waist = (abs(points[:, 0]) < 0.225) & (points[:, 1] > pelvis[1] - 0.045)
        triangles = (weighted @ frame - pivot)[faces[waist[faces].all(axis=1)]]
        return np.array([outside(section(triangles, y)) for y in (0.055, 0.065)])

    trousers = band(Library("bottoms-kaje-" + rig), "bottom67", "backEase")
    for cut in range(13, 19):
        assert (band(lib, f"vest{cut}") > trousers + 0.004).all(), (rig, cut)
    for cut in range(68, 98):
        distance = band(lib, f"top{cut}") - trousers
        assert np.min(-distance if cut in TUCKED else distance) > 0.002, (rig, cut)


def check(game):
    """Test 80 frames per rig on the base mesh and the fitted waist and shoulder targets."""
    stream = BytesIO(subprocess.check_output([game, "test", "herrenkontor", "poses"]))
    bones = stream.readline().decode().split()
    data = np.loadtxt(stream, comments="PASS")
    assert data.shape == (160, 1 + len(bones) * 12)
    total = 0
    for body, rig in enumerate(("male", "female"), 1):
        lib = Library("tops-hansekontor-" + rig)
        frames = data[data[:, 0] == body, 1:].reshape(80, -1, 3)
        seated(lib, rig, bones, frames[-1])
        for name, mesh in lib.meshes.items():
            modes = mesh["extras"]["targetNames"]
            for target in (None, "underShirt", "backEase", "underPoint"):
                if not target or target in modes:
                    flex(lib, name, bones, frames, target)
                    total += len(frames)
    print(f"PASS Hansekontor | {total} skinned meshes, walking, sprint, wave, carry, phone and seat")


if __name__ == "__main__":
    check(Path(sys.argv[1]).resolve())
