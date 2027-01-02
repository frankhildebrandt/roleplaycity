"""Store a finished library with 16-bit morphs, weights and skin coordinates. cgltf restores the floats on load."""

import numpy as np

TYPES = {5121: "u1", 5123: "<u2", 5122: "<i2", 5126: "<f4"}
WIDTHS = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def shorts(values):
    """Map offsets of up to one metre onto signed steps of 0.03 mm."""
    assert abs(values).max(initial=0) < 1
    return np.round(values * 32767).astype("<i2")


def corners(uv):
    return np.round(uv * 65535).astype("<u2")


def shares(weights):
    """Round four weights so that they still add up to exactly one. The strongest absorbs the remainder."""
    steps = np.round(weights * 65535).astype(int)
    steps[np.arange(len(steps)), weights.argmax(axis=1)] += 65535 - steps.sum(axis=1)
    return steps.astype("<u2")


class Repacker:
    """Rewrite every buffer view, converting only the accessors that tolerate it."""

    def __init__(self, library):
        self.library = library
        self.document, self.old = library.document, bytes(library.binary)
        self.views, self.document["bufferViews"] = self.document["bufferViews"], []
        library.binary = bytearray()

    def read(self, view, dtype, width):
        item = self.views[view]
        data = self.old[item["byteOffset"]:item["byteOffset"] + item["byteLength"]]
        return np.frombuffer(data, dtype).reshape(-1, width)

    def move(self, item, convert=None, component=None):
        """Copy one accessor into the new buffer. A conversion replaces its component type and drops stale bounds."""
        dtype, width = TYPES[item["componentType"]], WIDTHS[item["type"]]
        holder = item.get("sparse", {}).get("values", item)
        if "sparse" in item:
            indices = item["sparse"]["indices"]
            indices["bufferView"] = self.library.view(self.read(indices["bufferView"], "<u2", 1))
        if "bufferView" in holder:
            data = self.read(holder["bufferView"], dtype, width)
            holder["bufferView"] = self.library.view(convert(data) if convert else data)
        if convert:
            item.update(componentType=component, normalized=True)
            for key in ("min", "max"):
                if key in item:
                    item[key] = convert(np.array([item[key]])).ravel().tolist()


def inside(repacker, item):
    """Only skin coordinates lie in the unit square. Cloth counts its grain in metres."""
    if "bufferView" not in item or item["componentType"] != 5126:
        return False
    uv = repacker.read(item["bufferView"], "<f4", 2)
    return uv.min() >= 0 and uv.max() <= 1


def quantize(library, *, preserve_seams=False, morphs=("bust",)):
    repacker = Repacker(library)
    accessors = library.document["accessors"]
    jobs = {}
    for mesh in library.document["meshes"]:
        for part in mesh["primitives"]:
            attributes = part["attributes"]
            if not preserve_seams:
                jobs[attributes["WEIGHTS_0"]] = (shares, 5123)
            if not preserve_seams and inside(repacker, accessors[attributes["TEXCOORD_0"]]):
                jobs[attributes["TEXCOORD_0"]] = (corners, 5123)
            for i, target in enumerate(part.get("targets", ())):
                if preserve_seams and not mesh["extras"]["targetNames"][i].startswith(morphs):
                    continue
                jobs.update({index: (shorts, 5122) for index in target.values()
                             if accessors[index]["componentType"] == 5126})
    for index, item in enumerate(accessors):
        repacker.move(item, *jobs.get(index, ()))
