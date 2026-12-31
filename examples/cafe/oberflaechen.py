"""Small repeating prints and surface utilities for the opaque game shader."""

from math import cos, pi, sin, tau

import numpy as np
from PIL import Image, ImageDraw


def cloud(rng, grid, size, *, wrap=False):
    """Interpolate seeded mineral or glaze variation at the requested grain size."""
    data = rng.standard_normal(grid, dtype=np.float32)
    box = None
    if wrap:
        data = np.pad(data, ((0, 0), (2, 2)), mode="wrap")
        box = (2, 0, grid[1]+2, grid[0])
    return np.asarray(Image.fromarray(data).resize(size, Image.Resampling.BICUBIC, box=box))


def relief(height):
    """Encode slopes in texel units. The green channel points up the image."""
    dy, dx = np.gradient(height)
    normals = np.dstack((-dx, dy, np.ones_like(dx)))
    normals /= np.linalg.norm(normals, axis=2, keepdims=True)
    return np.rint(127.5 + 127.5 * normals).astype("uint8")


def timber(vertical=False, light=False):
    v, u = np.indices((256, 256)) / 256
    if vertical:
        u, v = v, u
    w = v * 20 + 0.19 * np.sin(u * tau + 11 * v) + 0.11 * np.sin(3 * u * tau - 8 * v)
    value = 1 + 0.091 * np.sin(w * 2.7) - 0.166 * (0.5 + 0.5 * np.cos(w * tau)) ** 3
    value += 0.038 * np.sin(w * 29) + 0.014 * np.sin(260 * v + np.sin(u * 19) * 1.5)
    if light:
        value = 0.55 + 0.45 * value
    base = (198, 139, 89) if light else (139, 77, 47)
    return (base * value[..., None]).clip(0, 255).astype("uint8")


def planks():
    """One light board of 34 cm with half a joint of 5 mm along both sides."""
    board = timber(light=True)
    for row, light in ((0, 0.35), (1, 0.55), (-1, 0.35), (-2, 0.62)):
        board[row] = (board[row] * light).astype("uint8")
    return board


def butt():
    """The end of two boards. It covers the place where they meet, for the same reason as the joints of planks()."""
    ends = planks()[:, 96:160].copy()
    for column, light in ((30, 0.62), (31, 0.35), (32, 0.35), (33, 0.62)):
        ends[:, column] = (ends[:, column] * light).astype("uint8")
    return ends


def stone():
    v, u = np.indices((256, 256)) / 256
    w = tau * (2 * u - 1.1 * v + 0.13 * np.sin(6 * v + 2 * u) + 0.039 * np.sin(30 * v + 18 * u))
    veining = np.exp(-50 * np.sin(w - 0.047 * np.cos(89 * u + 7 * v)) ** 2)
    value = 0.98 - 0.14 * veining - 0.049 * np.sin(w * 2) + 0.019 * np.sin(55 * u + 33 * v)
    return ((255, 242, 217) * value[..., None]).clip(0, 255).astype("uint8")


def tiles():
    canvas = Image.new("RGB", (256, 256), "#B9A384")
    d = ImageDraw.Draw(canvas)
    for j in range(4):
        for i in range(-1, 2):
            x, y = 128 * i + (j % 2) * 64, j * 64
            d.rectangle((x + 1, y + 1, x + 126, y + 62), fill="#E4D6B2")
            d.rectangle((x + 3, y + 3, x + 124, y + 59), fill="#F2E6C7")
            d.line((x + 6, y + 5, x + 121, y + 5), fill="#FFF2DE", width=2)
    return canvas


def mosaic():
    canvas = Image.new("RGB", (256, 256), "#E9DAB9")
    d = ImageDraw.Draw(canvas)
    for cx in (0, 128, 256):
        for cy in (0, 128, 256):
            for i in range(8):
                a = i * pi / 4
                points = [
                    (cx + cos(a + offset) * r, cy + sin(a + offset) * r)
                    for offset, r in [(0, 7), (0.285, 25), (0, 52), (-0.285, 25)]
                ]
                d.polygon(points, fill="#486453" if i % 2 else "#A65B38")
            d.ellipse((cx - 9, cy - 9, cx + 9, cy + 9), "#E8AE63", outline="#715439", width=3)
    for cx in (64, 192):
        for cy in (64, 192):
            d.polygon([(cx, cy - 26), (cx + 26, cy), (cx, cy + 26), (cx - 26, cy)], "#324C43")
            d.ellipse((cx - 10, cy - 10, cx + 10, cy + 10), "#C28A4D")
            d.rectangle((cx - 64, cy - 64, cx + 63, cy + 63), outline="#C3B59A")
    return canvas


def walnut():
    """Fine, dark grain for bent stock and narrow frame mouldings."""
    grain = timber(vertical=True)[::4, ::4]
    return (grain * (0.77, 0.75, 0.86)).astype("uint8")


def upholstery():
    """Offset threads with a muted green over-under pattern."""
    v, u = np.indices((64, 64))
    weave = np.sin(u * pi / 2) * np.cos(v * pi / 2)
    return ((37, 100, 79) * (1 + 0.11 * weave[..., None])).astype("uint8")


def crust():
    """Browned pastry with fine lamination and small toasted flecks."""
    v, u = np.indices((96, 96)) / 96
    folds = tau * (v * 14 + 0.35 * np.sin(tau * u) + 0.08 * np.sin(tau * (4 * u + 2 * v)))
    gain = 1 + 0.07 * np.sin(folds) - 0.12 * np.cos(folds / 2) ** 10
    gain += 0.045 * np.sin(tau * (u * 9 + v * 31)) * np.sin(tau * u * 39)
    return ((219, 136, 62) * gain[..., None]).astype("uint8")
