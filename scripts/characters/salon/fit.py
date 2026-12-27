"""Conform each authored guide to both baked skulls and transfer the facial shape keys."""

import numpy as np
from scipy.spatial import cKDTree

from garments import Library
from groom import unit
from source import OUTPUT
from .geometry import RADII, ramp


def displacement(model, attribute):
    """Expand a sparse position channel from the MakeHuman conversion."""
    item = model.document["accessors"][attribute]
    delta = np.zeros((item["count"], 3))
    if "sparse" not in item:
        return delta

    def read(key, dtype):
        i = item["sparse"][key]["bufferView"]
        view = model.document["bufferViews"][i]
        return np.frombuffer(model.source, dtype, view["byteLength"] // np.dtype(dtype).itemsize,
                             view["byteOffset"])

    delta[read("indices", "<u2")] = read("values", "<f4").reshape(-1, 3)
    return delta


class Head:
    def __init__(self, body):
        model = Library(OUTPUT / (body + ".glb"))
        doc = model.document
        skin = doc["skins"][0]
        self.joints = {}
        parents = {}
        pivots = -model.read(skin["inverseBindMatrices"])[:, 12:15]
        for i, index in enumerate(skin["joints"]):
            node = doc["nodes"][index]
            name = node["name"]
            self.joints[name] = (parents.get(index), pivots[i])
            parents.update({child: name for child in node.get("children", [])})
        self.origin = self.joints["head"][1] + ([0, .054, -.008] if body == "male" else [0, .043, -.005])
        self.scale = np.array([1., 1., 1.] if body == "male" else [.984, 1., .94])
        self.radius = RADII * self.scale
        mesh = next(x for x in doc["meshes"] if x["name"] == "skin")
        prim = mesh["primitives"][0]
        p = (model.read(prim["attributes"]["POSITION"]) - self.origin) * 1000
        x, y, z = p.T
        mask = (y > -93) & ((z > 51) | (y > -8)) & (abs(x) < 79)
        mask &= ~((abs(x) > 61) & (y < 13) & (z < 33) & (z > -24))
        self.scalp, indices = np.unique(p[mask], axis=0, return_index=True)
        self.normals = model.read(prim["attributes"]["NORMAL"])[mask][indices]
        self.tree = cKDTree(unit(self.scalp / self.radius))
        self.deltas = {}
        for name, target in zip(mesh["extras"]["targetNames"], prim["targets"]):
            if name in {"profile2", "profile3", "round", "square", "age"}:
                self.deltas[name] = displacement(model, target["POSITION"])[mask][indices]

    def project(self, points):
        """Blend the tangent planes of nearby skull vertices, leaving distant lengths free."""
        rays = unit(points / RADII)
        distance, idx = self.tree.query(rays, k=8)
        weights = 1. / (.012 + distance**2)**2
        weights /= weights.sum(axis=1, keepdims=True)

        def sample(data):
            return np.einsum("ni,nij->nj", weights, data[idx])

        direction = rays * self.radius
        normal = unit(sample(self.normals))
        tangent = ((sample(self.scalp) - direction) * normal).sum(axis=1)
        error = tangent / np.maximum((normal * unit(direction)).sum(axis=1), .45)
        follow = ramp(1.75, 1.12, np.linalg.norm(points / RADII, axis=1))
        follow *= ramp(.47, .24, distance[:, 0])
        base = points * self.scale + unit(direction) * (np.clip(error, -13., 10.) * follow)[:, None]
        offsets = {key: sample(delta) * follow[:, None] for key, delta in self.deltas.items()}
        for delta in offsets.values():
            delta[np.linalg.norm(delta, axis=1) < .00024] = 0
        return self.origin + base * .001, offsets

    def weights(self, points):
        """Anchor the cap to the head and blend loose ends into the rig's two hair joints."""
        links = np.zeros((len(points), len(self.joints)))
        joint = list(self.joints).index
        y, z = points[:, 1], points[:, 2]
        loose = ramp(-34, -174, y) * (.19 + .56 * ramp(6, 116, z))
        ends = ramp(-114, -254, y)
        links[:, joint("head")] = 1. - loose
        links[:, joint("hair")] = loose * (1. - ends)
        links[:, joint("ends")] = loose * ends
        return links
