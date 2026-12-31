"""Pressed linen and the handful of pastry flakes left beside it."""

from math import tau

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

import schrift
from formen import sheet


def linen():
    """Woven edging, a corner monogram and a thumb-sized spot of butter."""
    image = Image.new("RGB", (256, 192), "#FBEFD0")
    draw = ImageDraw.Draw(image)
    for inset, colour, width in ((6, schrift.PINE, 4), (13, "#3D7560", 2), (18, schrift.GOLD, 2)):
        draw.rectangle((inset, inset, 255 - inset, 191 - inset), outline=colour, width=width)
    for x in range(24, 234, 8):
        draw.line((x, 25, x + 3, 25), "#BA884C", 2)
        draw.line((x, 166, x + 3, 166), "#BA884C", 2)
    schrift.leaf(draw, 52, 127, 23, schrift.PINE, schrift.IVORY)
    y, x = np.indices((192, 256))
    weave = np.sin(x * tau / 3) * np.cos(y * tau / 3)
    stain = ((x - 182 + 4 * np.sin(y / 5)) / 25)**2 + ((y - 66 + 3 * np.sin(x / 4)) / 15)**2
    folds = 0.035 * np.sin(0.13 * x + 0.026 * y) + 0.015 * np.cos(0.31 * y - 0.08 * x)
    light = 0.98 + folds + 0.058 * weave - 0.12 * np.exp(-stain**2)
    return (np.asarray(image) * light[..., None]).clip(0, 255).astype("uint8")


def folds(rows, columns):
    """Sample the same diagonal pinch and upturned corner at every resolution, in mm."""
    x = [-96, -69, -34, -8, 15, 58, 95]
    y = [-73, -45, -19, 12, 41, 71]
    heights = [
        [2, 2, 6, 2, 11, 5, 3],
        [3, 2, 10, 4, 17, 7, 2],
        [2, 6, 3, 12, 23, 3, 4],
        [2, 2, 5, 17, 9, 2, 2],
        [2, 5, 11, 12, 4, 6, 9],
        [4, 7, 3, 2, 8, 4, 31],
    ]
    skew = [0, 5, 0, -6, -8, -14]
    points, uv = [], []
    for row in rows:
        for col in columns:
            u, v = x[col], y[row]
            px = u + skew[row] + (row * col % 7)
            py = v + (col * 5 + row * 2) % 9
            if row == 5 and col == 6:
                px, py = 78, 67
            points.append((px / 1000, py / 1000, heights[row][col] / 1000))
            uv.append((0.5 + u / 199, 0.5 - v / 151))
    return sheet(points, uv, len(columns), 0.002, 28)


def linde_serviette(k):
    k.texture("leinen", linen())
    for group, rows, cols in (("fine", range(6), range(7)), ("middle", [0, 2, 3, 5], [0, 2, 4, 6]),
                               ("distant", [0, 3, 5], [0, 3, 6])):
        k.put("leinen", folds(rows, cols), (0, 0, 0), group)


def linde_kruemel(k):
    """Chipped crust and pale torn edges, all with a flat contact patch."""
    flakes = [
        (-32, -6, 9, 5, 6, 18), (42, 13, 6, 4, 4, -39), (-5, 12, 5, 4, 5, 73),
        (16, -16, 5, 3, 3, -19), (-55, -22, 4, 3, 2, -44), (-18, 19, 3, 2, 2, 39),
        (52, 22, 3, 2, 3, 8), (2, 3, 4, 2, 2, 124), (-41, 3, 2, 2, 3, 54),
        (20, 7, 3, 2, 2, 14), (26, -6, 2, 2, 2, -41),
    ]
    shape = np.array([(-1, -0.43, 0), (0.7, -0.85, 0), (1, 0.31, 0), (-0.53, 0.81, 0),
                      (-0.61, -0.03, 0.82), (0.45, -0.29, 1), (0.29, 0.57, 0.45)])
    crust = [(0, 2, 1), (0, 3, 2), (0, 1, 5), (0, 5, 4), (1, 2, 5), (2, 6, 5), (2, 3, 6)]
    torn = [(3, 4, 6), (3, 0, 4), (4, 5, 6)]
    for group, count in (("fine", len(flakes)), ("middle", 5), ("distant", 2)):
        for i, (x, y, w, d, h, angle) in enumerate(flakes[:count]):
            points = shape * (w, d, h) / 1000
            colour = ("eiche", "ton", "kirsche")[i % 3]
            for tint, faces in ((colour, crust), ("gold", torn)):
                k.put(tint, gw.mesh(points, faces, crease_deg=20), (x / 1000, y / 1000, 0), group, (0, 0, angle))
