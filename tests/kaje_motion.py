"""Skin the shipped GLBs with the animation matrices emitted by the game."""

from io import BytesIO
from pathlib import Path
import subprocess
import sys

import numpy as np

from footwear_pose import PACKS
from wardrobe_assets import Library


PAIRS = {
    "bottom65": 158, "bottom66": 159, "bottom67": 163,
    "bottom68": 161, "bottom69": 158, "bottom70": 161,
    "overShorts9": 160, "overShortsLegs9": 160, "skirt24": 163,
    "swimBottom21": 1, "swimBottomEdge21": 1, "swimBottomTrim21": 1, "swimBottomLegs21": 1,
}


def motions(game):
    """Keep the original joint order in the stream so an omitted influence fails the weight check."""
    stream = BytesIO(subprocess.check_output([game, "test", "kaje", "poses"]))
    names = stream.readline().decode().split()
    data = np.loadtxt(stream, comments="PASS")
    assert data.shape[1] == 2 + len(names) * 12
    return names, data


def vertices(lib, name, bones, target):
    """Fold joint weights into homogeneous vertex positions before running the motion samples."""
    mesh = lib.meshes[name]
    prim, = mesh["primitives"]
    attrs = prim["attributes"]
    points = lib.read(attrs["POSITION"]).reshape(-1, 3)
    targets = mesh.get("extras", {}).get("targetNames", [])
    if target is not None:
        points = points + lib.read(prim["targets"][targets.index(target)]["POSITION"])
    joints = lib.read(attrs["JOINTS_0"]).reshape(-1, 4)
    weights = lib.read(attrs["WEIGHTS_0"]).reshape(-1, 4)
    factors = np.stack([(weights * (joints == lib.joints.index(j))).sum(axis=1) for j in bones], axis=1)
    assert np.allclose(factors.sum(axis=1), 1)
    weighted = np.c_[points, np.ones(len(points))][:, None, :] * factors[:, :, None]
    faces = lib.read(prim["indices"]).reshape(-1, 3)
    return points, faces, weighted.reshape(len(points), -1)


def flex(lib, name, bones, frames, target):
    """Reject collapsed triangles and measure extra stretch along every distinct cloth or sole edge."""
    points, faces, weighted = vertices(lib, name, bones, target)
    edges = np.stack((faces, np.roll(faces, 1, axis=1)), axis=2).reshape(-1, 2)
    a, b = np.unique(np.sort(edges, axis=1), axis=0).T
    lengths = np.linalg.norm(points[a] - points[b], axis=1)
    growth = 0
    for batch in np.array_split(frames, 16):
        xyz = weighted @ batch
        u, v, w = (xyz[:, i] for i in faces.T)
        area = np.linalg.norm(np.cross(v - u, w - u), axis=2)
        assert np.isfinite(xyz).all() and area.min() > 1e-12, (name, target, area.min())
        growth = max(growth, (np.linalg.norm(xyz[:, a] - xyz[:, b], axis=2) - lengths).max())
    limit = 0.030 if name.startswith("shoe") else 0.085
    assert growth < limit, (name, target, growth)


def check(game):
    bones, data = motions(game)
    checks = 0
    for i, body in enumerate(("male", "female"), 1):
        for family in ("bottoms", "skirts", "swimwear", "footwear"):
            lib = Library(f"{family}-kaje-{body}")
            for name, mesh in lib.meshes.items():
                available = mesh.get("extras", {}).get("targetNames", [])
                if family == "footwear":
                    cut = int(name.removesuffix("Sock")[-3:])
                    assert cut in PACKS["footwear-kaje"]
                    targets = (None, "tucked") if "tucked" in available else (None,)
                else:
                    cut = PAIRS[name]
                    targets = (None,) if "Legs" in name else ("backEase", "underShirt")
                rows = data[(data[:, 0] == i) & (data[:, 1] == cut), 2:]
                assert len(rows) >= 377
                for target in targets:
                    flex(lib, name, bones, rows.reshape(len(rows), -1, 3), target)
                    checks += len(rows)
    print(f"PASS {len(data)} sampled poses | {checks} skinned meshes, both rigs, bare and tucked shafts")


if __name__ == "__main__":
    check(Path(sys.argv[1]).resolve())
