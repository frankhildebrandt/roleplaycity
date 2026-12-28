"""Store the sequin gradients and share constant UVs and blank masks across all cuts."""

import numpy as np


def sequins(library, cut, waist):
    """Repurpose the unused lace-start corners on these two cuts for the sequin shader."""
    attrs = library.document["meshes"][-1]["primitives"][0]["attributes"]

    def attribute(name, width):
        accessor = library.document["accessors"][attrs[name]]
        view = library.document["bufferViews"][accessor["bufferView"]]
        data = np.frombuffer(library.binary, "<f4", accessor["count"] * width, view["byteOffset"])
        return data.reshape(-1, width)

    role, shade = attribute("TEXCOORD_1", 2).T
    x, y, _ = attribute("POSITION", 3).T
    insert = (role == 3) & (shade == 1)
    role[insert] = 5
    gradient = 0.85 + 0.18 * (y - waist) if cut.style == "zip" else 0.51 + abs(x) + 0.63 * (y - waist)
    shade[insert] = np.clip(gradient[insert], 0, 1)


def compact(library):
    """Keep the signed drape pivots exact. Shorter arrays can reuse an aligned subrange."""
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
