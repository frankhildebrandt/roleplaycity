"""Fit patterns to the exposed arm and hand in the distributed adult layer library."""

import numpy as np

from barber.face import locate
from complexion import fade
from dresses.shell import unit
from garments import Library
from gltf import Wardrobe
from salon.skull import Skull, displacement
from source import OUTPUT


class Layers:
    """Keep the original joint order, bind pose and four body-shape channels."""

    def __init__(self, body):
        self.source = Library(OUTPUT / f"layers-{body}.glb")
        self.joints = Skull.skeleton(self.source)
        self.library = Wardrobe(self.joints)
        self.library.document["asset"]["copyright"] = "RoleplayCity, rig and fitting surface CC0 MakeHuman"
        self.skin = Surface(self, "sportSkin")
        self.gloves = Surface(self, "gloves")


class Surface:
    def __init__(self, model, name):
        source = model.source
        mesh = next(m for m in source.document["meshes"] if m["name"] == name)
        part, = mesh["primitives"]
        data = {k: source.read(v) for k, v in part["attributes"].items()}
        self.points = data["POSITION"].astype(float)
        self.normals = data["NORMAL"]
        self.uv = data["TEXCOORD_0"]
        self.faces = source.read(part["indices"]).reshape(-1, 3)
        self.weights = np.zeros((len(self.points), len(model.joints)))
        np.put_along_axis(self.weights, data["JOINTS_0"].astype(int), data["WEIGHTS_0"], axis=1)
        targets = dict(zip(mesh["extras"]["targetNames"], part["targets"], strict=True))
        self.deltas = {k: displacement(source, t["POSITION"]) for k, t in targets.items()}
        self.turns = {k: displacement(source, t["NORMAL"]) for k, t in targets.items() if "NORMAL" in t}


class Arm:
    """Unroll around the elbow hinge. Length runs from shoulder (0) via elbow (1) to wrist (2)."""

    def __init__(self, model, sign):
        self.model, self.sign = model, sign
        self.side = "L" if sign < 0 else "R"
        self.skin = skin = model.skin
        shoulder, elbow, wrist = (model.joints[k + "_r"][1] for k in ("upperarm", "lowerarm", "hand"))
        upper, lower = elbow - shoulder, wrist - elbow
        self.forearm = unit(lower) * [sign, 1, 1]
        local = skin.points * [sign, 1, 1] - elbow
        a, b = (local @ v / (v @ v) for v in (upper, lower))
        t = fade(-0.49, 0.49, a + b)
        along = 1 + a + t * (b - a)
        axis = unit(upper + t[:, None] * (lower - upper))
        hinge = unit(np.cross(upper, lower))
        out = local @ hinge
        front = np.sum(local * np.cross(hinge, axis), axis=1)
        radius = np.hypot(out, front)
        angle = np.arctan2(front, out)
        faces = skin.faces
        keep = (skin.points[faces, 0] * sign > 0.145).all(axis=1)
        keep &= (radius[faces] < 0.092).all(axis=1)
        self.faces = faces[keep]
        corners = np.column_stack((along, angle * 0.16))[self.faces]
        turn = 2 * np.pi * 0.16
        corners[:, :, 1] -= turn * np.round((corners[:, :, 1] - corners[:, :1, 1]) / turn)
        self.chart = np.vstack([corners + [0, shift] for shift in (-turn, 0, turn)])
        self.faces = np.tile(self.faces, (3, 1))
        self.radius = radius[self.faces]

    def sample(self, along, angle):
        """Interpolate position, normal, weights and all morphs on the same skin triangle."""
        query = np.column_stack((along, 0.16 * ((angle + np.pi) % (2 * np.pi) - np.pi)))
        hit, bary = locate(query, self.chart, self.radius, near=48)
        assert np.max(abs(np.einsum("ni,nij->nj", bary, self.chart[hit]) - query)) < 0.00005
        faces = self.faces[hit]

        def sample(values):
            return np.einsum("ni,nij->nj", bary, values[faces])

        skin = self.skin
        deltas = {key: sample(delta) for key, delta in skin.deltas.items()}
        return sample(skin.points), unit(sample(skin.normals)), sample(skin.weights), deltas
