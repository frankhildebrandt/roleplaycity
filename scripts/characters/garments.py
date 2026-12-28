"""Split the two baked character GLBs offline. Run after bake.py, or rerun on the shipped files."""

import json
import struct

import numpy as np

from bake import OUTFITS
from complexion import fade
from garments_fit import CUTS, separate, trousers, upper, work_jacket
from gltf import Wardrobe
from source import OUTPUT


def dense(document, data, index):
    """Read a dense attribute emitted by gltf.Wardrobe."""
    item = document["accessors"][index]
    view = document["bufferViews"][item["bufferView"]]
    dtype = {5121: "u1", 5123: "<u2", 5126: "<f4"}[item["componentType"]]
    values = np.frombuffer(data, dtype, view["byteLength"] // np.dtype(dtype).itemsize, view["byteOffset"])
    return values.reshape(item["count"], -1)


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
            # The separate shirts retain the original skin for every subsequent bake and catalogue.
            parts = {mesh["name"]: mesh["primitives"][0]["attributes"] for mesh in self.document["meshes"]}
            for i, name in enumerate(OUTFITS, 1):
                parts[name]["WEIGHTS_0"] = parts[f"upper{i}"]["WEIGHTS_0"]
        self.binary = bytearray(self.source[:original["bytes"]])
        for key in keys:
            del self.document[key][original[key]:]

    def read(self, index):
        """Read the immutable source, even while the output buffer grows."""
        return dense(self.document, self.source, index)

    def add(self, source, name, faces=None, **attributes):
        """Store only changed attributes. Variations of the same cut share an index buffer."""
        primitive, = source["primitives"]
        replacements = {key: self.accessor(data, bounds=key == "POSITION") for key, data in attributes.items()}
        part = dict(primitive, attributes=primitive["attributes"] | replacements)
        if faces is not None:
            part["indices"] = self.accessor(faces.reshape(-1, 1), "<u2")
        mesh = dict(source, name=name, primitives=[part])
        self.append("nodes", {"name": name, "mesh": self.append("meshes", mesh), "skin": 0})
        return mesh

    def split(self):
        skin, = self.document["skins"]
        pivots = -self.read(skin["inverseBindMatrices"])[:, 12:15]
        joints = {self.document["nodes"][i]["name"]: p for i, p in zip(skin["joints"], pivots)}
        seams = []
        for i, name in enumerate(OUTFITS, 1):
            source = next(mesh for mesh in self.document["meshes"] if mesh["name"] == name)
            part, = source["primitives"]
            points = self.read(part["attributes"]["POSITION"])
            fabric = self.read(part["attributes"]["TEXCOORD_1"])
            faces = self.read(part["indices"]).reshape(-1, 3)
            top, legs = separate(i, points, faces, fabric, self.body)
            fitted = upper(i, points, top, legs, joints["pelvis"][1], self.body)
            shirt = self.add(source, f"upper{i}", top, **fitted)
            cut = trousers(i, points, joints)
            pants = self.add(source, f"trousers{i}", legs, **cut)
            variants = [source, pants]
            if i in CUTS:
                # Preserve the original jeans when putting a jacket over a matching outfit.
                cut = trousers(None, points, joints)
                variants.append(self.add(pants, f"denim{i}", **cut))
            ids = self.read(part["attributes"]["JOINTS_0"])
            original = self.read(part["attributes"]["WEIGHTS_0"])
            weights = original.copy()
            ease_seat(cut["POSITION"], joints, np.unique(legs), ids, weights)
            assert np.array_equal(weights[top], original[top])
            seams.append((variants, weights))
            if i == 2:
                uv = self.read(part["attributes"]["TEXCOORD_0"])
                jacket = work_jacket(fitted.get("POSITION", points), uv, joints)
                self.add(shirt, "upper9", **jacket)
            if i == 4:
                # Sample the unprinted cotton below the chest logo for the plain undershirt.
                uv = self.read(part["attributes"]["TEXCOORD_0"])
                self.add(shirt, "upper8", TEXCOORD_0=uv * [0.24, 0.42] + [0.05, 0.20])

        # Share the fitted legs without moving any existing buffer or accessor.
        for variants, weights in seams:
            index = self.accessor(weights)
            for mesh in variants:
                mesh["primitives"][0]["attributes"]["WEIGHTS_0"] = index


if __name__ == "__main__":
    for gender in ("male", "female"):
        path = OUTPUT / f"{gender}.glb"
        library = Library(path)
        library.split()
        library.save(path)
