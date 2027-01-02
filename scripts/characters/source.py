"""Read the CC0 MakeHuman mesh, target offsets and clothing attachments."""

from functools import lru_cache
import json
from pathlib import Path
import re

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "build/characters/mpfb/data"
PACK = ROOT / "build/characters/system"
OUTPUT = ROOT / "assets/characters"


class Mesh:
    def __init__(self, path, group=None):
        positions, coords, triangles = [], [], []
        self.groups = {}
        current = None
        for line in path.read_text().splitlines():
            if line.startswith("v "):
                positions.append(line.split()[1:4])
            elif line.startswith("vt "):
                coords.append(line.split()[1:3])
            elif line.startswith("g "):
                current = line.split()[1]
            elif line.startswith("f "):
                face = [ref.split("/") for ref in line.split()[1:]]
                if group and current != group:
                    self.groups.setdefault(current, set()).update(int(i[0]) - 1 for i in face)
                    continue
                corners = [(int(i[0]) - 1, int(i[1]) - 1) for i in face]
                for a, b in zip(corners[1:], corners[2:]):
                    triangles.append([corners[0], a, b])
        self.positions = np.array(positions, float)
        self.uv = np.array(coords, float)
        self.uv[:, 1] = 1 - self.uv[:, 1]
        self.triangles = np.array(triangles)


class Garment:
    def __init__(self, path):
        folder = PACK / path
        file = next(folder.glob("*.mhclo"))
        source, _, hidden = file.read_text().partition("delete_verts")
        header, rows = source.split("verts 0")
        self.mesh = Mesh(folder / re.search(r"^obj_file (.+)$", header, re.M).group(1).strip())
        self.scales = []
        for axis in "xyz":
            a, b, d = re.search(rf"{axis}_scale (\d+) (\d+) ([\d.]+)", header).groups()
            self.scales.append((int(a), int(b), float(d)))
        mapping = [s.split() for s in rows.splitlines() if s.strip() and s.strip()[0].isdigit()]
        assert len(mapping) == len(self.mesh.positions), file
        table = np.array([r if len(r) == 9 else [r[0], 0, 0, 1, 0, 0, 0, 0, 0] for r in mapping], float)
        self.refs = table[:, :3].astype(int)
        self.factors = table[:, 3:6, None]
        self.offset = table[:, 6:]
        self.hidden = set()
        for start, end in re.findall(r"(\d+)(?:\s*-\s*(\d+))?", hidden):
            self.hidden.update(range(int(start), int(end or start) + 1))

    def transfer(self, values):
        return (values[self.refs] * self.factors).sum(axis=1)

    def fit(self, positions):
        scale = [abs(positions[a, i] - positions[b, i]) / d for i, (a, b, d) in enumerate(self.scales)]
        return self.transfer(positions) + self.offset * scale

    def fabric(self, points, overalls):
        """Trace the trousers through UV islands so shirt, belt and sleeves keep clean seams."""
        vertices, uv = self.mesh.triangles.transpose(2, 0, 1)
        lower = np.zeros(len(self.mesh.uv), dtype=bool)
        if overalls:
            # The pinned work suit stores the shirt first, with separate islands for both straps.
            lower[uv[vertices >= 1115]] = True
        else:
            lower[uv[points[vertices, 1] < 0.5]] = True
            while True:
                connected = uv[lower[uv].any(axis=1)]
                if lower[connected].all():
                    break
                lower[connected] = True
        assert lower.any() and not lower.all() and (lower[uv].min(axis=1) == lower[uv].max(axis=1)).all()
        return np.column_stack((lower, np.zeros(len(lower))))


@lru_cache
def target(path, count):
    offsets = np.zeros((count, 3))
    rows = np.loadtxt(DATA / "targets" / (path + ".target.gz"))
    offsets[rows[:, 0].astype(int)] = rows[:, 1:]
    return offsets


def shape_bust(points, scale=1, rows=slice(None)):
    """Apply the same rest shape to the skin and the MakeHuman clothing helpers."""
    for name, weight in (
        ("breast-dist-decr", 0.32),
        ("breast-point-decr", 0.35),
        ("breast-volume-vert-down", 0.15),
        ("nipple-point-decr", 0.45),
    ):
        points[rows] += weight * target("breast/" + name, len(points))[rows] * scale


# Keep the joint order stable so the GPU palette is identical across all outfits.
BONES = ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "head"] + [
    f"{bone}_{side}" for side in ["l", "r"]
    for bone in ["clavicle", "upperarm", "lowerarm", "hand", "thigh", "calf", "foot", "ball"]
] + [
    f"{finger}_0{link}_{side}" for side in ["l", "r"]
    for finger in ["thumb", "index", "middle", "ring", "pinky"] for link in (1, 2, 3)
]


def skeleton(mesh, positions, eyes):
    folder = DATA / "rigs/standard"
    rig = json.loads((folder / "rig.game_engine.json").read_text())
    weights = json.loads((folder / "weights.game_engine.json").read_text())["weights"]
    joints = {}
    for name in BONES:
        bone = rig[name]
        indices = sorted(mesh.groups[bone["head"]["cube_name"]])
        joints[name] = (bone["parent"], positions[indices].mean(axis=0))
    for side, sign in [("l", -1), ("r", 1)]:
        eye = eyes[eyes[:, 0] * sign > 0]
        joints["eye_" + side] = ("head", (eye.min(axis=0) + eye.max(axis=0)) / 2)
    center = eyes.mean(axis=0)
    joints["hair"] = ("head", center + [0, 0.035, 0.196])
    joints["ends"] = ("hair", center + [0, -0.115, 0.221])
    skin = np.zeros((len(positions), len(joints)))
    for name, entries in weights.items():
        while entries and name not in joints:
            name = rig[name]["parent"]
        if entries:
            ids, values = np.array(entries).T
            skin[ids.astype(int), BONES.index(name)] += values
    return joints, skin
