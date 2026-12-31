"""The Pils head and the continuous wrap from its crown to the bottom of the beer."""

from math import tau
from random import Random

import numpy as np
from PIL import Image, ImageDraw


def pores(image, height):
    """Scatter a few open bubbles among smaller cells in the froth."""
    rng = Random(87)
    draw = ImageDraw.Draw(image, "RGBA")
    for _ in range(image.width * height // 15):
        x, y = rng.randrange(image.width), rng.randrange(height)
        r = rng.choice((0, 0, 0, 1, 1, 2))
        draw.ellipse((x - r, y - r, x + r, y + r), (174, 114, 55, rng.randrange(18, 66)))
        if r:
            draw.arc((x - r, y - r, x + r, y + r), 10, 155, (255, 255, 242, 195))
    return image


def foam():
    return pores(Image.new("RGB", (128, 128), "#FFF3D7"), 128)


def lager():
    """Join amber and foam with a ragged meniscus at 145 mm and a little condensation below."""
    h, w = 224, 336
    y, x = np.indices((h, w))
    a = tau * x / (w - 1)
    edge = (h - 1) * 34 / 161 + 1.8 * np.sin(3 * a) + .8 * np.cos(11 * a) + .5 * np.sin(37 * a)
    head = (y / edge).clip(0, 1)[..., None]
    beer = ((y - edge) / (h - edge)).clip(0, 1)[..., None]
    cream = (255, 243, 215) - head ** 2 * (17, 26, 43)
    body = (246, 165, 37) - beer ** 1.35 * (63, 84, 23)
    mix = ((y - edge + 1.8) / 4).clip(0, 1)[..., None]
    image = Image.fromarray((cream + mix * (body - cream)).astype("uint8"))
    pores(image, 43)
    rng = Random(208)
    draw = ImageDraw.Draw(image, "RGBA")
    for _ in range(180):
        u = rng.randrange(w)
        v = int(edge[0, u] + rng.gauss(0, 2.2))
        draw.ellipse((u, v, u + 1, v + 1), (255, 245, 204, rng.randrange(58, 158)))
    for _ in range(52):
        u, v = rng.randrange(4, w - 4), rng.randrange(55, h - 5)
        r = rng.choice((1, 1, 1, 2))
        draw.ellipse((u - r, v - r, u + r, v + r + 1), (119, 68, 23, 72))
        draw.point((u, v + r), (255, 241, 194, 169))
    return image
