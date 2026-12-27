"""Write game-ready, indexed glTF 2.0 primitives with aligned buffer views."""

import json
import math
import struct
import sys
from array import array

from .geometry import box
from .glb import require


class Output:
    def __init__(self):
        self.data = bytearray()
        self.doc = {"asset": {"version": "2.0", "generator": "RoleplayCity"},
                    "scene": 0, "scenes": [{"nodes": []}]}
        self.low = [math.inf] * 3
        self.high = [-math.inf] * 3

    def add(self, group, item):
        items = self.doc.setdefault(group, [])
        items.append(item)
        return len(items) - 1

    def view(self, data, target=None):
        offset = len(self.data)
        self.data.extend(data)
        self.data.extend(b"\0" * (-len(self.data) % 4))
        view = {"buffer": 0, "byteOffset": offset, "byteLength": len(data)}
        if target:
            view["target"] = target
        return self.add("bufferViews", view)

    def accessor(self, values, width, positions=False):
        indices = width == 1
        item = {"componentType": 5123 if indices else 5126, "count": len(values) // width,
                "type": "SCALAR" if indices else f"VEC{width}"}
        if not indices:
            require(all(map(math.isfinite, values)), "Transformed attribute exceeds float32 range")
        if positions:
            item["min"] = [min(values[i::3]) for i in range(3)]
            item["max"] = [max(values[i::3]) for i in range(3)]
            self.low = list(map(min, self.low, item["min"]))
            self.high = list(map(max, self.high, item["max"]))
        if sys.byteorder == "big":
            values.byteswap()
        item["bufferView"] = self.view(values.tobytes(), 34963 if indices else 34962)
        return self.add("accessors", item)

    def level(self, index, groups):
        primitives = [part for batch in groups.values() for part in batch.finish()]
        name = f"LOD{index}"
        mesh = self.add("meshes", {"name": name, "primitives": primitives})
        node = self.add("nodes", {"name": name, "mesh": mesh})
        self.doc["scenes"][0]["nodes"].append(node)
        triangles = sum(self.doc["accessors"][p["indices"]]["count"] for p in primitives) // 3
        return {"triangles": triangles, "batches": len(primitives)}

    @property
    def bounds(self):
        return box(self.low, self.high)

    def encode(self):
        self.doc["buffers"] = [{"byteLength": len(self.data)}]
        payload = json.dumps(self.doc, separators=(",", ":"), allow_nan=False).encode("utf-8")
        payload += b" " * (-len(payload) % 4)
        header = struct.pack("<4sIII4s", b"glTF", 2, 28 + len(payload) + len(self.data), len(payload), b"JSON")
        return header + payload + struct.pack("<I4s", len(self.data), b"BIN\0") + self.data


class Batch:
    """Share vertices only when all their attributes match, preserving UV seams and hard edges."""

    def __init__(self, output, material, textured):
        self.output = output
        self.material = material
        self.textured = textured
        self.vertices = {}
        self.indices = array("H")
        self.parts = []

    def extend(self, triangles):
        for triangle in triangles:
            count = len(self.vertices)
            split = count > 65532 and count + sum(v not in self.vertices for v in set(triangle)) > 65535
            if split or len(self.indices) >= 3_000_000:
                self._flush()
            for vertex in triangle:
                self.indices.append(self.vertices.setdefault(vertex, len(self.vertices)))

    def _attribute(self, start, width):
        data = array("f", (n for row in self.vertices for n in row[start:start + width]))
        return self.output.accessor(data, width, positions=start == 0)

    def _flush(self):
        attrs = {"POSITION": self._attribute(0, 3), "NORMAL": self._attribute(3, 3)}
        if self.textured:
            attrs["TEXCOORD_0"] = self._attribute(6, 2)
        self.parts.append({"attributes": attrs, "indices": self.output.accessor(self.indices, 1),
                           "material": self.material, "mode": 4})
        self.vertices.clear()
        self.indices = array("H")

    def finish(self):
        if self.indices:
            self._flush()
        return self.parts
