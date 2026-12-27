"""Split the two baked character GLBs offline. Run after bake.py, or rerun on the shipped files."""

import json
import struct

import numpy as np

from bake import OUTFITS
from garments_fit import CUTS, separate, trousers, upper, work_jacket
from gltf import Wardrobe
from source import OUTPUT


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
        self.binary = bytearray(self.source[:original["bytes"]])
        for key in keys:
            del self.document[key][original[key]:]

    def read(self, index):
        """Read a dense attribute emitted by gltf.Wardrobe."""
        item = self.document["accessors"][index]
        view = self.document["bufferViews"][item["bufferView"]]
        dtype = {5123: "<u2", 5126: "<f4"}[item["componentType"]]
        values = np.frombuffer(self.source, dtype, view["byteLength"] // np.dtype(dtype).itemsize,
                               view["byteOffset"])
        return values.reshape(item["count"], -1)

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
        for i, name in enumerate(OUTFITS, 1):
            source = next(mesh for mesh in self.document["meshes"] if mesh["name"] == name)
            part, = source["primitives"]
            points = self.read(part["attributes"]["POSITION"])
            fabric = self.read(part["attributes"]["TEXCOORD_1"])
            faces = self.read(part["indices"]).reshape(-1, 3)
            top, legs = separate(i, points, faces, fabric, self.body)
            fitted = upper(i, points, top, legs, joints["pelvis"][1], self.body)
            shirt = self.add(source, f"upper{i}", top, **fitted)
            pants = self.add(source, f"trousers{i}", legs, **trousers(i, points, joints))
            if i in CUTS:
                # Preserve the original jeans when putting a jacket over a matching outfit.
                self.add(pants, f"denim{i}", **trousers(None, points, joints))
            if i == 2:
                uv = self.read(part["attributes"]["TEXCOORD_0"])
                jacket = work_jacket(fitted.get("POSITION", points), uv, joints)
                self.add(shirt, "upper9", **jacket)
            if i == 4:
                # Sample the unprinted cotton below the chest logo for the plain undershirt.
                uv = self.read(part["attributes"]["TEXCOORD_0"])
                self.add(shirt, "upper8", TEXCOORD_0=uv * [0.24, 0.42] + [0.05, 0.20])


if __name__ == "__main__":
    for gender in ("male", "female"):
        path = OUTPUT / f"{gender}.glb"
        library = Library(path)
        library.split()
        library.save(path)
