"""Keep both libraries small without changing the bind pose, skin seams or morphs."""

import numpy as np


def fabric_uvs(library):
    """Use normalized 16-bit coordinates for the planar fabric UVs only."""
    accessors = library.document["accessors"]
    for mesh in library.document["meshes"]:
        attrs = mesh["primitives"][0]["attributes"]
        if "_DETAIL" in attrs:
            continue
        uv = accessors[attrs["TEXCOORD_0"]]
        view = library.document["bufferViews"][uv["bufferView"]]
        start = view["byteOffset"]
        points = np.frombuffer(library.binary, "<f4", 2 * uv["count"], offset=start)
        assert np.all((0 <= points) & (points <= 1))
        values = np.rint(points * 65535).astype("<u2")
        library.binary[start:start + values.nbytes] = values.tobytes()
        view["byteLength"] = values.nbytes
        uv.update(componentType=5123, normalized=True)


def compact(library):
    """Share exact aligned subranges, including blank masks of different lengths."""
    fabric_uvs(library)
    data = bytearray()
    for view in sorted(library.document["bufferViews"], key=lambda item: -item["byteLength"]):
        start = view["byteOffset"]
        block = library.binary[start:start + view["byteLength"]]
        offset = data.find(block)
        if offset < 0 or offset % 4:
            offset = len(data)
            data.extend(block)
            data.extend(bytes(-len(data) % 4))
        view["byteOffset"] = offset
    library.binary = data
