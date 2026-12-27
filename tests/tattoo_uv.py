"""Check all 3,072 default placements on the shipped studio meshes with NumPy, SciPy and Pillow."""

import struct

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

from wardrobe_assets import ASSETS, Library

INK = ASSETS / "ink"


def centroids(lib, mesh):
    """Subdivision of the head preserves each original UV centroid in its middle triangle."""
    part, = lib.meshes[mesh]["primitives"]
    uv = lib.read(part["attributes"]["TEXCOORD_0"]).reshape(-1, 2).astype(float)
    faces = lib.read(part["indices"]).reshape(-1, 3)
    return uv[faces].mean(axis=1)


def coverage(stream, skin):
    """Count artwork texels on actual skin triangles, excluding seam padding and clothing cutouts."""
    count, triangles, _, _ = struct.unpack("<4H", stream.read(8))
    vertices = np.frombuffer(stream.read(count * 8), "<u2").reshape(-1, 4)
    faces = np.frombuffer(stream.read(triangles * 6), "<u2").reshape(-1, 3)
    uv = vertices[:, :2] / 65536
    design = vertices[:, 2:].view("<i2") / 8192
    distance, _ = skin.query(uv[faces].mean(axis=1))
    grid = (np.arange(256) + 0.5) / 256 - 0.5
    visible = np.zeros((256, 256), dtype=bool)
    for tri in design[faces[distance < 1.1e-5]]:
        x0, y0 = np.searchsorted(grid, tri.min(axis=0))
        x1, y1 = np.searchsorted(grid, tri.max(axis=0), side="right")
        if x1 <= x0 or y1 <= y0:
            continue
        x, y = grid[None, x0:x1], grid[y0:y1, None]
        inside = np.ones((y1 - y0, x1 - x0), dtype=bool)
        for a, b in zip(tri, np.roll(tri, -1, axis=0)):
            inside &= (b[0] - a[0]) * (y - a[1]) <= (b[1] - a[1]) * (x - a[0]) + 1e-8
        visible[y0:y1, x0:x1] |= inside
    return visible


def check():
    alpha = np.asarray(Image.open(INK / "flash.png").getchannel("A"))
    masks = alpha.reshape(4, 256, 8, 256).transpose(0, 2, 1, 3).reshape(32, -1)
    total = masks.sum(axis=1)
    assert total.min() > 0
    with (INK / "regions.bin").open("rb") as stream:
        assert stream.read(8) == b"RPCINK1\n"
        for body in ("male", "female"):
            base, layers = Library(body), Library("layers-" + body)
            skin = cKDTree(np.vstack([centroids(base, "skin"), centroids(layers, "sportSkin"),
                                     centroids(layers, "feet")]))
            minimum = 1.0
            for region in range(1, 49):
                visible = coverage(stream, skin)
                share = masks[:, visible.ravel()].sum(axis=1) / total
                assert visible[128, 128] and share.min() > 0.95, (body, region, share.argmin() + 1, share.min())
                minimum = min(minimum, share.min())
            print(f"{body}: 48 regions × 32 motifs, minimum ink coverage {minimum:.2%}")
        assert not stream.read(1)


if __name__ == "__main__":
    check()
