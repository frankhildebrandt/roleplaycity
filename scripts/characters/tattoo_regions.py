"""Bake the two bind poses into compact, indexed UV-to-design triangles (NumPy and SciPy)."""

import re
import struct

import numpy as np

from layers_mesh import Model
from source import OUTPUT, ROOT
from tattoo_regions_anchors import regions
from tattoo_regions_map import Skin


def pack(triangles, region):
    """Store UV at 1/32 texel precision and local coordinates in 1/8192 design widths."""
    corners = np.rint(triangles.reshape(-1, 4) * [65536, 65536, 8192, 8192])
    assert (corners[:, :2] >= 0).all() and (corners[:, :2] < 65536).all()
    assert np.abs(corners[:, 2:]).max() < 32768
    vertices, indices = np.unique(corners.astype("<i4"), axis=0, return_inverse=True)
    indices = indices.reshape(-1, 3)
    travel = np.rint(region.travel * 8192 / region.size).astype(int)
    header = struct.pack("<4H", len(vertices), len(indices), *travel)
    return header + vertices.astype("<u2").tobytes() + indices.astype("<u2").tobytes()


def bake():
    """Use the same order as the saved character codes and editor catalogue."""
    catalogue = ROOT / "games/linden/tattoos/regions.lua"
    names = re.findall(r'name = "([^"]+)"', catalogue.read_text(encoding="utf-8"))
    assert len(names) == len(set(names)) == 48
    data = bytearray(b"RPCINK1\n")
    for gender, height in (("male", 1.81), ("female", 1.70)):
        model = Model(gender, height)
        skin = Skin(model)
        for region, name in zip(regions(model), names, strict=True):
            assert region.name == name, (region.name, name)
            data.extend(pack(skin.triangles(region), region))
    return data


if __name__ == "__main__":
    result = bake()
    path = OUTPUT / "ink/regions.bin"
    path.parent.mkdir(exist_ok=True)
    path.write_bytes(result)
    print(f"{path}: {len(result):,} bytes")
