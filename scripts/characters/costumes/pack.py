"""Keep both libraries small without changing the bind pose, skin seams or morphs."""

import numpy as np

from garments import dense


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
        if (points < 0).any():
            continue
        assert np.all((0 <= points) & (points <= 1))
        values = np.rint(points * 65535).astype("<u2")
        library.binary[start:start + values.nbytes] = values.tobytes()
        view["byteLength"] = values.nbytes
        uv.update(componentType=5123, normalized=True)


def separate(library, pieces):
    """Append index lists only. Complete looks keep their original meshes, UVs and morphs."""
    for source in list(library.document["meshes"]):
        name = source["name"]
        if name not in pieces:
            continue
        primitive, = source["primitives"]
        faces = dense(library.document, library.binary, primitive["indices"]).reshape(-1, 3).copy()
        cut, head = pieces[name]
        for prefix, rows in (("costumeBody", ~head), ("costumeHead", head)):
            if not rows.any() or (prefix == "costumeHead" and cut == 12):
                continue
            part = primitive.copy()
            if not rows.all():
                part["indices"] = library.accessor(faces[rows].reshape(-1, 1), "<u2")
            label = prefix + name.removeprefix("costume")
            mesh = dict(source, name=label, primitives=[part])
            library.append("nodes", {"name": label, "mesh": library.append("meshes", mesh), "skin": 0})


def compact(library, pieces, original):
    """Share aligned subranges while preserving the original binary as an exact prefix."""
    fabric_uvs(library)
    separate(library, pieces)
    data = bytearray()
    views = library.document["bufferViews"]
    for view in sorted(views[:original], key=lambda item: -item["byteLength"]) + views[original:]:
        start = view["byteOffset"]
        block = library.binary[start:start + view["byteLength"]]
        offset = data.find(block)
        while offset >= 0 and offset % 4:
            offset = data.find(block, offset + 4 - offset % 4)
        if offset < 0:
            offset = len(data)
            data.extend(block)
            data.extend(bytes(-len(data) % 4))
        view["byteOffset"] = offset
    library.binary = data
