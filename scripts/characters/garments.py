"""Split the two baked character GLBs offline. Run after bake.py, or rerun on the shipped files."""

import json
import struct

import numpy as np

from garments_drape import SHORT, arm_reach
import garments_drape
import layers_drape
from bake import OUTFITS
from complexion import fade
from garments_fit import CUTS, separate, trousers, upper, work_jacket
from gltf import Wardrobe
from source import OUTPUT

# Shirts that rest on the shoulder with less than 5 mm of room above the skin.
CLOSE = (4, 6)


def dense(document, data, index):
    """Read a dense attribute emitted by gltf.Wardrobe."""
    item = document["accessors"][index]
    view = document["bufferViews"][item["bufferView"]]
    dtype = {5121: "u1", 5123: "<u2", 5126: "<f4"}[item["componentType"]]
    values = np.frombuffer(data, dtype, view["byteLength"] // np.dtype(dtype).itemsize, view["byteOffset"])
    return values.reshape(item["count"], -1)


def ease_shoulder(points, joints, rows, ids, weights, *, short=False):
    """Spread the sleeve's pull across the armhole as the arm lowers. A short cuff stays around the arm."""
    for side, sign in (("l", -1), ("r", 1)):
        name = "upperarm_" + side
        arm = ids[rows] == list(joints).index(name)
        share = (weights[rows] * arm).sum(axis=1)
        rest = (weights[rows] * ~arm).sum(axis=1)
        x, y, z = (points[rows] - joints[name]).T
        blend = fade(0.020, -0.040, y) * fade(-0.215, -0.120, y)
        blend *= fade(0.117, 0.052, abs(x)) * fade(0.158, 0.080, abs(z))
        if short:
            blend *= fade(0.52, 0.28, arm_reach(points[rows], joints))
        seam = (blend > 0) & (share > 0) & (rest > 0)
        target = fade(-0.090, 0.060, sign * x[seam] + 0.20 * y[seam])
        carried = share[seam]
        pull = carried + (target - carried) * blend[seam]
        weights[rows[seam]] *= np.where(arm[seam], (pull / carried)[:, None],
                                        ((1 - pull) / rest[seam])[:, None])


def ease_seat(points, joints, rows, ids, weights, *, short=False):
    """Ease the fly from pelvis to thighs without folding it inside out when seated."""
    width, centre, length = (0.070, 0.020, 0.290) if short else (0.110, 0.030, 0.390)
    x, height, z = (points - joints["pelvis"]).T
    blend = fade(width, centre, abs(x)) * fade(0.095, 0.012, z)
    blend *= fade(0, -0.065, height) * fade(-0.320, -0.200, height)
    rows = rows[blend[rows] > 0]
    bones = list(joints)
    ids = ids[rows]
    thighs = np.isin(ids, [bones.index("thigh_l"), bones.index("thigh_r")])
    pelvis = ids == bones.index("pelvis")
    share = (weights[rows] * thighs).sum(axis=1)
    assert (share > 0).all() and pelvis.any(axis=1).all()
    transfer = (share - fade(0, -length, height[rows])) * blend[rows]
    weights[rows] *= 1 - thighs * (transfer / share)[:, None]
    weights[rows, pelvis.argmax(axis=1)] += transfer


class Library(Wardrobe):
    """Append index sets to a baked GLB, sharing its skin and morph targets."""

    def __init__(self, path):
        self.body = path.stem
        data = path.read_bytes()
        magic, version, size, length, kind = struct.unpack_from("<4sIII4s", data)
        assert (magic, version, size, kind) == (b"glTF", 2, len(data), b"JSON")
        self.document = json.loads(data[20:20 + length])
        self.source = memoryview(data)[28 + length:]
        keys = ("meshes", "nodes", "accessors", "bufferViews")
        # Regenerate just the appended parts when working from the distributed libraries.
        original = self.document.setdefault("extras", {}).setdefault("garments", {
            "bytes": len(self.source), **{key: len(self.document[key]) for key in keys},
        })
        if len(self.document["meshes"]) > original["meshes"]:
            # Older exports kept the original weights on the shirts. New ones retain their accessor IDs.
            parts = {mesh["name"]: mesh["primitives"][0]["attributes"] for mesh in self.document["meshes"]}
            sources = original.get("weights", {})
            for i, name in enumerate(OUTFITS, 1):
                parts[name]["WEIGHTS_0"] = sources.get(name, parts[f"upper{i}"]["WEIGHTS_0"])
                parts[name].pop("_DRAPE", None)
        for name, accessors in original.get("skin", {}).items():
            part, = next(mesh for mesh in self.document["meshes"] if mesh["name"] == name)["primitives"]
            part["attributes"]["WEIGHTS_0"], part["indices"] = accessors
        for name, accessor in original.get("shoulders", {}).items():
            part, = next(mesh for mesh in self.document["meshes"] if mesh["name"] == name)["primitives"]
            part["attributes"]["POSITION"] = accessor
        self.binary = bytearray(self.source[:original["bytes"]])
        for key in keys:
            del self.document[key][original[key]:]

    def read(self, index):
        """Read the immutable source, even while the output buffer grows."""
        return dense(self.document, self.source, index)

    def add(self, source, name, faces=None, *, fall=None, **attributes):
        """Store only changed attributes. Variations of the same cut share an index buffer."""
        primitive, = source["primitives"]
        replacements = {key: self.accessor(data, bounds=key == "POSITION") for key, data in attributes.items()}
        part = dict(primitive, attributes=primitive["attributes"] | replacements)
        if fall is not None:
            part["attributes"].pop("_DRAPE", None)
            self.drape(part["attributes"], layers_drape.encode(fall))
        if faces is not None:
            part["indices"] = self.accessor(faces.reshape(-1, 1), "<u2")
        mesh = dict(source, name=name, primitives=[part])
        self.append("nodes", {"name": name, "mesh": self.append("meshes", mesh), "skin": 0})
        return mesh

    def fall(self, number, points, top, legs, joints, *, attached=False):
        """Visit only the active half of a shared vertex buffer, including both sides of UV seams."""
        down = np.zeros_like(points)
        if top is not None:
            rows = np.unique(top)
            down[rows] = garments_drape.upper(number, points[rows], joints, self.body, attached=attached)
        if legs is not None:
            rows = np.unique(legs)
            down[rows] = garments_drape.legs(points[rows])
        return down

    def ease_skin(self, name, joints, sources):
        """Carry the skin inside a short sleeve along the same eased path. End it well behind the cuff."""
        part, = next(mesh for mesh in self.document["meshes"] if mesh["name"] == name)["primitives"]
        attributes = part["attributes"]
        sources[name] = [attributes["WEIGHTS_0"], part["indices"]]
        points, faces = self.read(attributes["POSITION"]), self.read(part["indices"]).reshape(-1, 3)
        along = arm_reach(points, joints)
        faces = faces[(along[faces] > 0.48).any(axis=1) | (abs(points[faces, 0]) < 0.12).all(axis=1)]
        weights = self.read(attributes["WEIGHTS_0"]).copy()
        ease_shoulder(points, joints, np.unique(faces), self.read(attributes["JOINTS_0"]), weights, short=True)
        attributes["WEIGHTS_0"] = self.accessor(weights)
        part["indices"] = self.accessor(faces.reshape(-1, 1), "<u2")

    def recess_shoulder(self, name, sources):
        """Lower the skin below a close shoulder seam, so a raised arm cannot push it through.

        The seam shared with the head stays."""
        part, = next(mesh for mesh in self.document["meshes"] if mesh["name"] == name)["primitives"]
        attributes = part["attributes"]
        sources[name] = attributes["POSITION"]
        points = self.read(attributes["POSITION"]).copy()
        normals = self.read(attributes["NORMAL"]).astype("<f4")
        normals /= np.linalg.norm(normals, axis=1, keepdims=True)
        head, = next(mesh for mesh in self.document["meshes"] if mesh["name"] == "skin")["primitives"]
        head = self.read(head["attributes"]["POSITION"])[np.unique(self.read(head["indices"]))]
        seam = np.array([np.linalg.norm(head - point, axis=1).min() for point in points])
        x = abs(points[:, 0])
        depth = 0.010 * fade(0.066, 0.092, x) * fade(0.240, 0.190, x)
        depth *= fade(0.20, 0.55, normals[:, 1]) * fade(0, 0.018, seam)
        points -= normals * depth[:, None]
        attributes["POSITION"] = self.accessor(points, bounds=True)

    def split_skin(self, shoulder):
        """Allow either the head or both hands to stay visible, sharing every skin and morph attribute."""
        skin = next(mesh for mesh in self.document["meshes"] if mesh["name"] == "skin")
        part, = skin["primitives"]
        faces = self.read(part["indices"]).reshape(-1, 3)
        above = self.read(part["attributes"]["POSITION"])[faces, 1] > shoulder
        assert np.all(above == above[:, :1])
        self.add(skin, "skinHead", faces[above[:, 0]])
        self.add(skin, "skinHands", faces[~above[:, 0]])

    def split(self):
        skin, = self.document["skins"]
        pivots = -self.read(skin["inverseBindMatrices"])[:, 12:15]
        joints = {self.document["nodes"][i]["name"]: p for i, p in zip(skin["joints"], pivots)}
        source_weights = {}
        self.document["extras"]["garments"]["weights"] = source_weights
        seams = []
        for i, name in enumerate(OUTFITS, 1):
            source = next(mesh for mesh in self.document["meshes"] if mesh["name"] == name)
            part, = source["primitives"]
            points = self.read(part["attributes"]["POSITION"])
            fabric = self.read(part["attributes"]["TEXCOORD_1"])
            faces = self.read(part["indices"]).reshape(-1, 3)
            top, legs = separate(i, points, faces, fabric, self.body)
            combined = self.fall(i, points, top, legs, joints, attached=True)
            self.drape(part["attributes"], layers_drape.encode(combined))
            fitted = upper(i, points, top, legs, joints["pelvis"][1], self.body)
            fall = self.fall(i, fitted.get("POSITION", points), top, None, joints)
            shirt = self.add(source, f"upper{i}", top, fall=fall, **fitted)
            cut = trousers(i, points, joints)
            fall = self.fall(i, cut["POSITION"], None, legs, joints)
            pants = self.add(source, f"trousers{i}", legs, fall=fall, **cut)
            variants = [source, shirt, pants]
            if i in CUTS:
                # Preserve the original jeans when putting a jacket over a matching outfit.
                cut = trousers(None, points, joints)
                fall = self.fall(i, cut["POSITION"], None, legs, joints)
                variants.append(self.add(pants, f"denim{i}", fall=fall, **cut))
            ids = self.read(part["attributes"]["JOINTS_0"])
            source_weights[name] = part["attributes"]["WEIGHTS_0"]
            original = self.read(source_weights[name])
            weights = original.copy()
            ease_seat(cut["POSITION"], joints, np.unique(legs), ids, weights)
            assert np.array_equal(weights[top], original[top])
            ease_shoulder(points, joints, np.unique(top), ids, weights, short=i in SHORT)
            seams.append((variants, weights))
            if i == 2:
                uv = self.read(part["attributes"]["TEXCOORD_0"])
                jacket = work_jacket(fitted.get("POSITION", points), uv, joints)
                fall = self.fall(i, jacket["POSITION"], top, None, joints)
                variants.append(self.add(shirt, "upper9", fall=fall, **jacket))
            if i == 4:
                # Sample the unprinted cotton below the chest logo for the plain undershirt.
                uv = self.read(part["attributes"]["TEXCOORD_0"])
                variants.append(self.add(shirt, "upper8", TEXCOORD_0=uv * [0.24, 0.42] + [0.05, 0.20]))

        # Share the fitted weights without moving any existing buffer or accessor.
        for variants, weights in seams:
            index = self.accessor(weights)
            for mesh in variants:
                mesh["primitives"][0]["attributes"]["WEIGHTS_0"] = index
        sources = self.document["extras"]["garments"]["skin"] = {}
        for i in SHORT:
            self.ease_skin(f"trim{i}", joints, sources)
        sources = self.document["extras"]["garments"]["shoulders"] = {}
        for i in CLOSE:
            self.recess_shoulder(f"trim{i}", sources)
        self.split_skin(joints["upperarm_r"][1])


if __name__ == "__main__":
    for gender in ("male", "female"):
        path = OUTPUT / f"{gender}.glb"
        library = Library(path)
        library.split()
        library.save(path)
