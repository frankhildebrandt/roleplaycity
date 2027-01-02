"""Check the shipped character libraries with NumPy, without a window or the original modelling data."""

import itertools
import json
from pathlib import Path
import struct

import numpy as np

from cloth_edges import open_legs


ASSETS = Path(__file__).resolve().parents[1] / "assets" / "characters"
ANGLES = np.linspace(0, 2 * np.pi, 72, endpoint=False)
HEIGHTS = np.linspace(-0.027, 0.081, 10)
SEATED_ANGLES = np.linspace(0, 2 * np.pi, 360, endpoint=False)
FLY_RAYS = np.array(list(itertools.product(np.linspace(-0.030, 0.030, 13), np.linspace(-0.080, -0.010, 15))))


TYPES = {5121: "u1", 5122: "<i2", 5123: "<u2", 5126: "<f4"}


class Library:
    """Read the dense attributes and sparse morphs emitted by scripts/characters/gltf.py. The 16-bit values
    of scripts/characters/quantize.py return as floats."""

    def __init__(self, name):
        self.name = name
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
        data = self.stored(item)
        if not item.get("normalized") or item["componentType"] == 5121:
            return data
        return (data / np.iinfo(data.dtype).max).astype("<f4")

    def stored(self, item):
        dtype = TYPES[item["componentType"]]
        if "bufferView" in item:
            return self.view(item["bufferView"], dtype)
        width = {"VEC2": 2, "VEC3": 3}[item["type"]]
        points = np.zeros((item["count"], width), dtype=dtype)
        if "sparse" in item:
            sparse = item["sparse"]
            indices = self.view(sparse["indices"]["bufferView"], "<u2")
            points[indices] = self.view(sparse["values"]["bufferView"], dtype).reshape(-1, width)
        return points

    def garment(self, name):
        mesh = self.meshes[name]
        part, = mesh["primitives"]
        assert self.doc["materials"][part["material"]]["alphaMode"] == "OPAQUE", name
        points = self.read(part["attributes"]["POSITION"]).reshape(-1, 3)
        faces = self.read(part["indices"]).reshape(-1, 3)
        morphs = dict(zip(mesh["extras"]["targetNames"], part["targets"], strict=True))
        offsets = {key: self.read(value["POSITION"]).reshape(-1, 3) for key, value in morphs.items()}
        return points, faces, offsets


def section(triangles, height, angles=ANGLES):
    """Include both endpoints when the same seam rounds to either side of the zero ray."""
    above = triangles[:, :, 1] > height
    cross = above != np.roll(above, 1, axis=1)
    a, b = triangles[cross], np.roll(triangles, 1, axis=1)[cross]
    t = (height - a[:, 1]) / (b[:, 1] - a[:, 1])
    points = a + t[:, None] * (b - a)
    left, right = np.arctan2(points[:, 0], points[:, 2]).reshape(-1, 2).T
    span = (right - left + np.pi) % (2 * np.pi) - np.pi
    start = left + np.minimum(span, 0)
    distance = (angles[:, None] - start) % (2 * np.pi)
    return ((distance <= abs(span) + 1e-12) | (distance >= 2 * np.pi - 1e-12)).any(axis=1)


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


def seated(base, name, garment, pelvis, build, fitness, short=0):
    """Flex both thighs by 82 degrees using the selected mesh's own joint weights."""
    attrs = base.meshes[name]["primitives"][0]["attributes"]
    joints = base.read(attrs["JOINTS_0"]).reshape(-1, 4)
    weights = base.read(attrs["WEIGHTS_0"]).reshape(-1, 4)
    vertices = morph(garment, pelvis, build, fitness, short)
    posed = vertices.copy()
    angle = np.deg2rad(82)
    c, s = np.cos(angle), np.sin(angle)
    for side in ("thigh_l", "thigh_r"):
        bone = base.joints.index(side)
        weight = (weights * (joints == bone)).sum(axis=1)
        pivot = -base.bind[bone, 12:15] - pelvis
        yz = vertices[:, 1:] - pivot[1:]
        posed[:, 1:] += weight[:, None] * (yz @ [[c, s], [-s, c]] - yz)
    return posed[garment[1]]


def check_seated(base, jacket, pelvis, build, fitness):
    """The padded jacket used to separate from its jeans here."""
    triangles = seated(base, "male_casualsuit05", jacket, pelvis, build, fitness)
    waist = (abs(triangles[:, :, 0]) < 0.33).all(axis=1)
    waist &= (triangles[:, :, 1].min(axis=1) < 0.082) & (triangles[:, :, 1].max(axis=1) > 0.04)
    band = triangles[waist]
    for height in np.arange(0.04, 0.082, 0.001):
        assert section(band, height, SEATED_ANGLES).all(), ("Seated waistband", build, fitness, height)


def lower_halves(base, garments, bottoms, sets):
    """Reuse the split indices so jacket hems cannot mask a folded fly in a complete outfit."""
    def material(name):
        return base.meshes[name]["primitives"][0]["material"]

    cuts = {name: garments[name] for name in bottoms}
    legs = {material(name): garment[1] for name, garment in cuts.items()}
    for name in sets:
        points, _, offsets = garments[name]
        cuts[name] = (points, legs[material(name)], offsets)
    return cuts


def fly_covered(triangles):
    """Trace front rays along the seated fly. The nearest fabric must face the viewer."""
    near = (triangles[:, :, 0].min(axis=1) <= 0.030) & (triangles[:, :, 0].max(axis=1) >= -0.030)
    near &= (triangles[:, :, 1].min(axis=1) <= -0.010) & (triangles[:, :, 1].max(axis=1) >= -0.080)
    a, b, c = triangles[near].transpose(1, 0, 2)
    u, v = b - a, c - a
    area = np.cross(u, v)[:, 2]
    divisor = np.where(area != 0, area, 1)
    x, y = FLY_RAYS.T[:, :, None] - a[:, :2].T[:, None]
    s = (x * v[:, 1] - y * v[:, 0]) / divisor
    t = (y * u[:, 0] - x * u[:, 1]) / divisor
    hit = (area != 0) & (s >= 0) & (t >= 0) & (s + t <= 1)
    depth = np.where(hit, a[:, 2] + s * u[:, 2] + t * v[:, 2], np.inf)
    return hit.any(axis=1).all() and (area[depth.argmin(axis=1)] < 0).all()


def signed_area(points, faces):
    """Project the sleeve along the back view, preserving each triangle's winding."""
    a, b, c = points[faces].transpose(1, 0, 2)
    u, v = b - a, c - a
    return 0.5 * (u[:, 0] * v[:, 1] - u[:, 1] * v[:, 0])


def check_sleeve(base, name, garment, build, fitness):
    """Lower each arm by 30 degrees. Allow small creases, but no broad inverted underarm panel."""
    attr = base.meshes[name]["primitives"][0]["attributes"]
    bones = base.read(attr["JOINTS_0"]).reshape(-1, 4)
    weights = base.read(attr["WEIGHTS_0"]).reshape(-1, 4)
    for side, sign in (("l", -1), ("r", 1)):
        joint = base.joints.index("upperarm_" + side)
        local = morph(garment, -base.bind[joint, 12:15], build, fitness)
        faces = garment[1]
        x, y, z = local[faces].mean(axis=1).T
        panel = faces[(abs(x) < 0.064) & (abs(y + 0.085) < 0.067) & (z > 0.052)]
        pull = (weights * (bones == joint)).sum(axis=1)
        angle = np.deg2rad(30 * sign)
        c, s = np.cos(angle), np.sin(angle)
        flat = local[:, :2]
        lowered = flat + pull[:, None] * (flat @ [[c, -s], [s, c]] - flat)
        outside = panel[signed_area(flat, panel) > 0]
        area = -np.minimum(0, signed_area(lowered, outside)).sum()
        assert len(outside) and area < 0.0003, ("Sleeve fold", name, side, build, fitness, area)


def check_skin(base):
    """Keep the original skin intact and partition its triangles without copying vertices or targets."""
    skin = base.meshes["skin"]
    source, = skin["primitives"]
    faces = base.read(source["indices"]).reshape(-1, 3)
    points = base.read(source["attributes"]["POSITION"]).reshape(-1, 3)
    head = points[faces, 1] > -base.bind[base.joints.index("upperarm_r"), 13]
    assert np.all(head == head[:, :1]) and 0 < head.sum() < head.size
    for name, selected in (("skinHead", head[:, 0]), ("skinHands", ~head[:, 0])):
        mesh = base.meshes[name]
        part, = mesh["primitives"]
        assert mesh["extras"] == skin["extras"]
        assert part == dict(source, indices=part["indices"])
        assert np.array_equal(base.read(part["indices"]), faces[selected].ravel())


def check(body):
    base, layers = Library(body), Library("layers-" + body)
    assert base.joints == layers.joints and np.array_equal(base.bind, layers.bind)
    check_skin(base)
    pelvis = -base.bind[base.joints.index("pelvis"), 12:15]
    for name in ("frame", "reader", "round"):
        assert {"nose-incr", "depth-incr"} <= set(base.meshes[name]["extras"]["targetNames"]), name
    tops = [f"upper{i}" for i in range(1, 10)]
    bottoms = [f"trousers{i}" for i in range(1, 8)] + [f"denim{i}" for i in (2, 4, 5, 6)]
    sets = [name for name in base.meshes if name.startswith("male_")]
    assert len(sets) == 7
    garments = {name: base.garment(name) for name in tops + bottoms + sets}
    cuts = lower_halves(base, garments, bottoms, sets)
    shorts = layers.garment("shorts")
    open_legs(*shorts[:2])
    for build, fitness in itertools.product(np.linspace(-1, 1, 9), np.linspace(-1, 1, 7)):
        visible = {key: coverage(item, pelvis, build, fitness) for key, item in garments.items()}
        for name in sets:
            assert visible[name].all(), (body, build, fitness, name)
        for name in tops:
            check_sleeve(base, name, garments[name], build, fitness)
        check_seated(base, garments["male_casualsuit05"], pelvis, build, fitness)
        for name, cut in cuts.items():
            triangles = seated(base, name, cut, pelvis, build, fitness)
            assert fly_covered(triangles), ("Seated fly", body, name, build, fitness)
        for cut in (0, 1):
            visible[cut] = coverage(shorts, pelvis, build, fitness, cut)
            triangles = seated(layers, "shorts", shorts, pelvis, build, fitness, cut)
            assert fly_covered(triangles), ("Seated shorts", body, cut, build, fitness)
        for top, bottom in itertools.product(tops, bottoms + [0, 1]):
            assert (visible[top] | visible[bottom]).all(), (body, build, fitness, top, bottom)
    print(f"PASS {body} | 63 shapes, opaque waist, seated fly and jacket, open shorts hems, matching skeletons and glasses")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)
