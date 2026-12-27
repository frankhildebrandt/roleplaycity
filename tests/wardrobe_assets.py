"""Check the shipped character libraries with NumPy, without a window or the original modelling data."""

import itertools
import json
from pathlib import Path
import struct

import numpy as np


ASSETS = Path(__file__).resolve().parents[1] / "assets" / "characters"
ANGLES = np.linspace(0, 2 * np.pi, 72, endpoint=False)
HEIGHTS = np.linspace(-0.027, 0.081, 10)
SEATED_ANGLES = np.linspace(0, 2 * np.pi, 360, endpoint=False)


class Library:
    """Read the dense attributes and sparse morphs emitted by scripts/characters/gltf.py."""

    def __init__(self, name):
        data = (ASSETS / f"{name}.glb").read_bytes()
        length, = struct.unpack_from("<I", data, 12)
        self.doc = json.loads(data[20:20 + length])
        self.buffer = memoryview(data)[28 + length:]
        self.meshes = {mesh["name"]: mesh for mesh in self.doc["meshes"]}
        skin, = self.doc["skins"]
        self.joints = [self.doc["nodes"][i]["name"] for i in skin["joints"]]
        self.bind = self.read(skin["inverseBindMatrices"]).reshape(-1, 16)

    def view(self, index, dtype):
        view = self.doc["bufferViews"][index]
        data = self.buffer[view["byteOffset"]:][:view["byteLength"]]
        return np.frombuffer(data, dtype)

    def read(self, index):
        item = self.doc["accessors"][index]
        if "bufferView" in item:
            return self.view(item["bufferView"], {5121: "u1", 5123: "<u2", 5126: "<f4"}[item["componentType"]])
        points = np.zeros((item["count"], 3), dtype=np.float32)
        if "sparse" in item:
            sparse = item["sparse"]
            indices = self.view(sparse["indices"]["bufferView"], "<u2")
            points[indices] = self.view(sparse["values"]["bufferView"], "<f4").reshape(-1, 3)
        return points

    def garment(self, name):
        mesh = self.meshes[name]
        part, = mesh["primitives"]
        assert self.doc["materials"][part["material"]]["alphaMode"] == "OPAQUE", name
        points = self.read(part["attributes"]["POSITION"]).reshape(-1, 3)
        faces = self.read(part["indices"]).reshape(-1, 3)
        morphs = dict(zip(mesh["extras"]["targetNames"], part["targets"], strict=True))
        offsets = {key: self.read(value["POSITION"]) for key, value in morphs.items()}
        return points, faces, offsets


def section(triangles, height, angles=ANGLES):
    """Project the horizontal intersection segments onto rays from the pelvis."""
    above = triangles[:, :, 1] > height
    cross = above != np.roll(above, 1, axis=1)
    a, b = triangles[cross], np.roll(triangles, 1, axis=1)[cross]
    t = (height - a[:, 1]) / (b[:, 1] - a[:, 1])
    points = a + t[:, None] * (b - a)
    left, right = np.arctan2(points[:, 0], points[:, 2]).reshape(-1, 2).T
    span = (right - left + np.pi) % (2 * np.pi) - np.pi
    start = left + np.minimum(span, 0)
    return (((angles[:, None] - start) % (2 * np.pi)) <= abs(span)).any(axis=1)


def morph(garment, pelvis, build, fitness, short=0):
    points, _, offsets = garment
    vertices = points - pelvis + short * offsets.get("short", 0)
    for key, value in (("build", build), ("fitness", fitness)):
        vertices += abs(value) * offsets[key + ("-decr" if value < 0 else "-incr")]
    return vertices


def coverage(garment, pelvis, build, fitness, short=0):
    triangles = morph(garment, pelvis, build, fitness, short)[garment[1]]
    near = (triangles[:, :, 1].min(axis=1) < HEIGHTS[-1]) & (triangles[:, :, 1].max(axis=1) > HEIGHTS[0])
    return np.array([section(triangles[near], height) for height in HEIGHTS])


def check_seated(base, jacket, pelvis, build, fitness):
    """Flex both thighs by 82 degrees. The padded jacket used to separate from its jeans here."""
    attrs = base.meshes["male_casualsuit05"]["primitives"][0]["attributes"]
    joints = base.read(attrs["JOINTS_0"]).reshape(-1, 4)
    weights = base.read(attrs["WEIGHTS_0"]).reshape(-1, 4)
    vertices = morph(jacket, pelvis, build, fitness)
    posed = vertices.copy()
    angle = np.deg2rad(82)
    c, s = np.cos(angle), np.sin(angle)
    for side in ("thigh_l", "thigh_r"):
        bone = base.joints.index(side)
        weight = (weights * (joints == bone)).sum(axis=1)
        pivot = -base.bind[bone, 12:15] - pelvis
        yz = vertices[:, 1:] - pivot[1:]
        posed[:, 1:] += weight[:, None] * (yz @ [[c, s], [-s, c]] - yz)
    triangles = posed[jacket[1]]
    waist = (abs(triangles[:, :, 0]) < 0.33).all(axis=1)
    waist &= (triangles[:, :, 1].min(axis=1) < 0.082) & (triangles[:, :, 1].max(axis=1) > 0.04)
    band = triangles[waist]
    for height in np.arange(0.04, 0.082, 0.001):
        assert section(band, height, SEATED_ANGLES).all(), ("Seated waistband", build, fitness, height)


def check(body):
    base, layers = Library(body), Library("layers-" + body)
    assert base.joints == layers.joints and np.array_equal(base.bind, layers.bind)
    pelvis = -base.bind[base.joints.index("pelvis"), 12:15]
    for name in ("frame", "reader", "round"):
        assert {"nose-incr", "depth-incr"} <= set(base.meshes[name]["extras"]["targetNames"]), name
    tops = [f"upper{i}" for i in range(1, 10)]
    bottoms = [f"trousers{i}" for i in range(1, 8)] + [f"denim{i}" for i in (2, 4, 5, 6)]
    sets = [name for name in base.meshes if name.startswith("male_")]
    assert len(sets) == 7
    garments = {name: base.garment(name) for name in tops + bottoms + sets}
    shorts = layers.garment("shorts")
    faces = shorts[1]
    edges = np.column_stack((faces.ravel(), np.roll(faces, 1, axis=1).ravel()))
    _, counts = np.unique(np.sort(edges, axis=1), axis=0, return_counts=True)
    assert (counts == 2).all(), "Open base layer"
    for build, fitness in itertools.product(np.linspace(-1, 1, 9), np.linspace(-1, 1, 7)):
        visible = {key: coverage(item, pelvis, build, fitness) for key, item in garments.items()}
        for name in sets:
            assert visible[name].all(), (body, build, fitness, name)
        check_seated(base, garments["male_casualsuit05"], pelvis, build, fitness)
        for cut in (0, 1):
            visible[cut] = coverage(shorts, pelvis, build, fitness, cut)
        for top, bottom in itertools.product(tops, bottoms + [0, 1]):
            assert (visible[top] | visible[bottom]).all(), (body, build, fitness, top, bottom)
    print(f"PASS {body} | 63 shapes, opaque waist, seated jacket, closed shorts, matching skeletons and glasses")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)
