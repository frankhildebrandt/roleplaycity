"""Thrown and fluted stoneware with a dipped foot and a rolled gilt mouth."""

import greenware as gw
import numpy as np

from oberflaechen import cloud, relief


def glaze():
    """Pool the slip along the twelve flutes and let the foot glaze creep above its line."""
    rng = np.random.default_rng(42)
    size = (384, 256)
    y, x = np.indices(size[::-1])

    def noise(h, w):
        return cloud(rng, (h, w), size, wrap=True)

    grain = noise(68, 96)
    flecks = (noise(166, 248) - 1.86).clip(0, 1)
    pool = (1 - np.cos(x * np.pi / 16))**2 * np.exp(-((y - 155) / 55)**2)
    slip = 1.8*grain - 2*pool - 29*flecks + 2*noise(12, 31)
    rim = y + 0.45 * noise(3, 10)
    foot = y + 0.9*noise(3, 18) + 1.4*pool
    green = ((foot >= 197) & (foot < 215)) | ((rim > 34) & (rim < 37))
    gold = ((rim > 16) & (rim < 30)) | ((foot > 191) & (foot < 193)) | ((foot > 212) & (foot < 215))
    image = np.full((*y.shape, 3), (249, 236, 208), dtype=float)
    image[green] = (28, 84, 66)
    image[gold] = (219, 170, 94)
    image[:16] = np.linspace((60, 75, 58), (229, 218, 180), 16)[:, None]
    image += slip[..., None] * (1.2, 1, 0.65)
    orm = np.full_like(image, (255, 0, 0), dtype="uint8")
    orm[:, :, 1] = 56 + 0.8*pool + 5*grain + 54*flecks
    orm[gold, 1] = 77 - 2*slip[gold]
    orm[gold, 2] = 206
    normal = relief(0.023*grain - 0.12*flecks + 0.06*gold)
    return image.clip(0, 255).astype("uint8"), orm, normal


def vessel(profile, sides):
    """Continue the neck into an open well. The cut stems rest on its floor at 84 mm."""
    part = gw.draw(gw.revolve(np.array(profile) / 1000, sides=sides, crease_deg=48))
    xyz, normals = part.positions.copy(), part.normals.copy()
    r = np.linalg.norm(xyz[:, :2], axis=1) * 1000
    z = np.rint(1000 * xyz[:, 2])
    if sides == 48:
        angle = 12 * np.arctan2(xyz[:, 1], xyz[:, 0])
        amplitude = np.interp(z, (24, 75, 98, 158, 179), (0, 1.96, 1.8, 0.3, 0))
        amplitude[r < 40] = 0
        tangent = xyz[:, (1, 0)] * (-1000, 1000) / r[:, None]
        xyz[:, :2] *= (1 + amplitude * np.cos(angle) / r)[:, None]
        normals[:, :2] += tangent * (12 * amplitude * np.sin(angle) / r)[:, None]
        normals /= np.linalg.norm(normals, axis=1, keepdims=True)
    v = 230 - z
    inside = r < 31
    v[inside] = 6 + (z[inside] - 84) / 15
    floor = (z == 84) & (normals[:, 2] > 0.9)
    bottom = (z == 0) & (normals[:, 2] < -0.99)
    v[floor] = 4 + 3 * part.uv0[floor, 1]
    v[bottom] = 230 + 14 * part.uv0[bottom, 1]
    uv = np.column_stack((part.uv0[:, 0], v / 256))
    return gw.mesh(xyz, part.indices, normals=normals, uv0=uv)


def blumenvase(k):
    image, orm, normal = glaze()
    k.texture("seladon", image, finish=orm, normal=normal)
    fine = [(45, 0), (57, 6), (64, 14), (68, 24), (71.7, 75), (70, 98), (62, 121),
            (45, 158), (34, 179), (33, 194), (37, 199), (37, 206), (34, 210),
            (28, 210), (26, 206), (26, 84)]
    middle = [(45, 0), (67, 23), (73.66, 78), (69, 104), (34, 179), (36, 199),
              (34, 210), (27, 210), (26, 84)]
    distant = [(45, 0), (73.66, 67), (36, 210), (26, 210), (26, 84)]
    for group, profile, sides in (("fine", fine, 48), ("middle", middle, 12), ("distant", distant, 8)):
        k.put("seladon", vessel(profile, sides), (0, 0, 0), group)
