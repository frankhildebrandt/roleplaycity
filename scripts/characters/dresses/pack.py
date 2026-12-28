"""Share identical skin attributes and sparse index arrays across the GLB meshes."""


def compact(library):
    """Share identical bytes while retaining a separate view for each glTF attribute layout."""
    data, offsets = bytearray(), {}
    for view in library.document["bufferViews"]:
        start = view["byteOffset"]
        block = bytes(library.binary[start:start + view["byteLength"]])
        if block not in offsets:
            offsets[block] = len(data)
            data.extend(block)
            data.extend(bytes(-len(data) % 4))
        view["byteOffset"] = offsets[block]
    library.binary = data
