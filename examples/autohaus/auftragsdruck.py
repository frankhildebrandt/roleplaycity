"""Küstenwagen order slip and the grain of a well-used document wallet."""

from functools import lru_cache
from math import hypot
from random import Random

import numpy as np
from PIL import Image, ImageDraw

from bezuege import label
from examples.finish import Finish, normals, packed
from grafik import CREAM, GOLD, INK, SEA, car, text, wings

# Two pixels per millimetre. The seam follows the cut, including the thumb notch.
LIP = ((2, 10), (192, 34), (200, 44), (213, 52), (228, 55), (244, 54),
       (256, 49), (265, 43), (458, 67), (468, 69), (472, 73), (474, 80))


@lru_cache
def order():
    """Match the display car and the selected trim to the actual swatch and wheel codes."""
    sheet = Image.new("RGB", (420, 594), CREAM)
    d = ImageDraw.Draw(sheet)
    d.rectangle((0, 0, 419, 68), INK)
    text(d, 170, 35, "AUFTRAG", 34)
    text(d, 327, 35, "N° 0147", 21, GOLD)
    d.rectangle((0, 69, 419, 169), "#b0e1dc")
    d.ellipse((285, 77, 369, 161), GOLD)
    car(d, 312, 141, .52)
    text(d, 113, 106, "Küstenwagen", 27, INK, width=189)
    text(d, 112, 140, "2 TÜREN   /   82 kW", 17, INK)
    rows = (("Lack", "Koralle / Elfenbein"), ("Bezug", label(3, "  ")), ("Felge", "Sund"), ("Übergabe", ""))
    for i, (field, value) in enumerate(rows):
        y = 198+44*i
        text(d, 72, y, field, 18, SEA)
        text(d, 245, y, value, 20, INK, width=195)
        d.line((22, y+21, 398, y+21), "#adbbb6", 2)
        d.rectangle((364, y-10, 384, y+10), outline=INK, width=2)
        if i < 3:
            d.line((361+i, y-3, 372, y+6+i, 390+i, y-16+i), "#295481", 4)
    d.line((189, 338, 214, 317, 223, 314, 216, 326, 202, 341, 235, 320, 228, 336,
            249, 325, 246, 334, 257, 328, 267, 329, 289, 322, 281, 332, 311, 325), "#295481", 3)
    return sheet


def sewn_edge(d, path):
    """Abrade the raised welt locally, leaving the sunken stitching intact."""
    rng = Random(53)
    d.line(path, "#123447", 10, "curve")
    for (x, y), (u, v) in zip(path, path[1:]):
        count = max(1, round(hypot(u-x, v-y)/10))
        dx, dy = (u-x)/count, (v-y)/count
        for i in range(count):
            a, b = x+i*dx, y+i*dy
            d.line((a, b, a+.61*dx, b+.61*dy), "#d8bc89", 2)
            if rng.randrange(4) == 0:
                for _ in range(5):
                    h, k = a+dy+rng.randint(-3, 3), b-dx+rng.randint(-3, 3)
                    d.line((h, k, h+.75*dx, k+.75*dy), rng.choice(("#826951", "#bea272", "#557274")))


@lru_cache
def leather():
    grain = np.random.default_rng(14).integers(-4, 5, (36, 40))
    grain = np.tile(grain, (9, 12))
    cover = Image.fromarray(([22, 63, 80]+grain[..., None]).astype("uint8"))
    relief = Image.fromarray((172+grain*5).astype("uint8"))
    d = ImageDraw.Draw(cover)
    seam = [(x, y+13) for x, y in LIP if x < 460] + [(460, 291), (456, 301), (446, 305), (2, 305)]
    d.line(LIP, "#62848a", 5)
    sewn_edge(d, seam)
    ImageDraw.Draw(relief).line(seam, 58, 8, "curve")
    for side in (-1, 1):
        wings(d, 238+side*35, 185, 122, side)
    d.circle((238, 188), 26, "#142b3a")
    d.circle((238, 188), 21, GOLD)
    finish = Finish(.55, depth=.42)
    return cover, (packed(relief, finish), normals(relief, finish))
