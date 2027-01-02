"""Write a glTF 2.0 wardrobe with skinned parts and sparse facial targets."""

import json
import struct

import numpy as np


def normals(positions, triangles):
    a, b, c = positions[triangles].transpose(1, 0, 2)
    faces = np.cross(b - a, c - a)
    result = np.zeros_like(positions)
    for indices in triangles.T:
        np.add.at(result, indices, faces)
    length = np.linalg.norm(result, axis=1)
    result[length < 1e-10] = [0, 1, 0]
    return result / np.linalg.norm(result, axis=1)[:, None]


class Wardrobe:
    """Collect skinned parts. With "compact", a target that moves most vertices is stored whole, without an index list."""

    def __init__(self, joints):
        self.compact = False
        self.binary = bytearray()
        self.document = {
            "asset": {"version": "2.0", "generator": "RoleplayCity", "copyright": "CC0 MakeHuman"},
            "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [], "meshes": [],
            "accessors": [], "bufferViews": [], "materials": [], "textures": [], "images": [],
        }
        bind = np.tile(np.eye(4), (len(joints), 1, 1))
        nodes = self.document["nodes"]
        for i, (name, (parent, point)) in enumerate(joints.items()):
            offset = point
            if parent in joints:
                offset = point - joints[parent][1]
                nodes[list(joints).index(parent)].setdefault("children", []).append(i)
            nodes.append({"name": name, "translation": offset.tolist()})
            bind[i, 3, :3] = -point
        self.document["skins"] = [{
            "joints": list(range(len(joints))), "skeleton": 0,
            "inverseBindMatrices": self.accessor(bind.reshape(-1, 16)),
        }]

    def append(self, key, item):
        self.document[key].append(item)
        return len(self.document[key]) - 1

    def view(self, data):
        start = len(self.binary)
        self.binary.extend(data.tobytes())
        self.binary.extend(bytes(-len(self.binary) % 4))
        return self.append("bufferViews", {"buffer": 0, "byteOffset": start, "byteLength": data.nbytes})

    def accessor(self, data, dtype="<f4", bounds=False, sparse=False):
        data = np.asarray(data, dtype)
        item = {"count": len(data), "componentType": {"<f4": 5126, "<u2": 5123, "u1": 5121}[dtype],
                "type": {1: "SCALAR", 2: "VEC2", 3: "VEC3", 4: "VEC4", 16: "MAT4"}[data.shape[-1]]}
        if sparse:
            active = np.where(np.max(np.abs(data), axis=1) > 1e-7)[0]
            data[np.max(np.abs(data), axis=1) <= 1e-7] = 0
            if self.compact and data[active].nbytes + 2 * len(active) > data.nbytes:
                item["bufferView"] = self.view(data)
            elif len(active):
                item["sparse"] = {"count": len(active),
                                  "indices": {"bufferView": self.view(active.astype("<u2")), "componentType": 5123},
                                  "values": {"bufferView": self.view(data[active])}}
        else:
            item["bufferView"] = self.view(data)
        if bounds:
            item.update(min=data.min(axis=0).tolist(), max=data.max(axis=0).tolist())
        return self.append("accessors", item)

    def drape(self, attrs, vectors):
        """Store only moving vertices. An absent attribute leaves the whole cut pinned."""
        if vectors.any():
            attrs["_DRAPE"] = self.accessor(vectors, "u1", sparse=True)
            self.document["accessors"][attrs["_DRAPE"]]["normalized"] = True

    def part(self, name, mesh, positions, weights, texture, *, targets=None, colors=None, visible=True, drape=None):
        pairs, indices = np.unique(mesh.triangles.reshape(-1, 2), axis=0, return_inverse=True)
        assert len(pairs) < 65536
        vertex, uv = pairs.T
        triangles = getattr(mesh, "smoothing", mesh.triangles[:, :, 0])
        normal = mesh.normals if hasattr(mesh, "normals") else normals(positions, triangles)
        influences = np.maximum(0, weights[vertex])
        joints = np.argsort(-influences, axis=1, kind="stable")[:, :4]
        values = np.take_along_axis(influences, joints, axis=1)
        assert np.all(values.sum(axis=1) > 0), name
        joints[values == 0] = 0
        attrs = {
            "POSITION": self.accessor(positions[vertex], bounds=True),
            "NORMAL": self.accessor(normal[vertex]),
            "TEXCOORD_0": self.accessor(mesh.uv[uv]),
            "JOINTS_0": self.accessor(joints, "u1"),
            "WEIGHTS_0": self.accessor(values / values.sum(axis=1, keepdims=True)),
        }
        if colors is not None:
            attrs["_DETAIL"] = self.accessor(colors[vertex])
        if drape is not None:
            self.drape(attrs, drape[vertex])
        if hasattr(mesh, "secondary"):
            attrs["TEXCOORD_1"] = self.accessor(mesh.secondary[vertex])
        elif hasattr(mesh, "uv_detail"):
            attrs["TEXCOORD_1"] = self.accessor(mesh.uv_detail[uv], sparse=getattr(mesh, "sparse_detail", False))
        source = self.append("images", {"uri": texture})
        index = self.append("textures", {"source": source})
        material = self.append("materials", {
            "name": name, "doubleSided": True, "alphaMode": "MASK" if texture.endswith("png") else "OPAQUE",
            "pbrMetallicRoughness": {"baseColorTexture": {"index": index}, "metallicFactor": 0},
        })
        primitive = {"attributes": attrs, "indices": self.accessor(indices.reshape(-1, 1), "<u2"),
                     "material": material}
        part = {"name": name, "primitives": [primitive]}
        if targets:
            part["extras"] = {"targetNames": list(targets)}
            primitive["targets"] = []
            for delta in targets.values():
                target = {"POSITION": self.accessor(delta[vertex], bounds=True, sparse=True)}
                if not hasattr(mesh, "normals"):
                    change = normals(positions + delta, triangles) - normal
                    target["NORMAL"] = self.accessor(change[vertex], sparse=True)
                primitive["targets"].append(target)
        node = self.append("nodes", {"name": name, "mesh": self.append("meshes", part), "skin": 0})
        if visible:
            self.document["scenes"][0]["nodes"].append(node)

    def save(self, path):
        self.document["buffers"] = [{"byteLength": len(self.binary)}]
        payload = json.dumps(self.document, separators=(",", ":"), allow_nan=False).encode()
        payload += b" " * (-len(payload) % 4)
        with path.open("wb") as file:
            file.write(struct.pack("<4sIII4s", b"glTF", 2, 28 + len(payload) + len(self.binary), len(payload), b"JSON"))
            file.write(payload)
            file.write(struct.pack("<I4s", len(self.binary), b"BIN"))
            file.write(self.binary)
