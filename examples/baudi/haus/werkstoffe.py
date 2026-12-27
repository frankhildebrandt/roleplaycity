"""Small repeating albedo maps for Baudi. Authoring coordinates use +Z up and +Y into the store."""

from functools import lru_cache
from random import Random

from PIL import Image, ImageDraw


@lru_cache
def terrazzo():
    """Polished concrete with fine aggregate and four panels of sawn joints per repeat."""
    image = Image.new("RGB", (384, 384), "#d8d6ca")
    draw, rng = ImageDraw.Draw(image), Random(8703)
    for _ in range(3500):
        x, y = rng.randrange(384), rng.randrange(384)
        tint = rng.choice(("#bebfb5", "#e7e5d9", "#c9cabe", "#efece0"))
        draw.line((x, y, x + rng.randrange(3), y + rng.randrange(2)), tint)
    for i in (0, 192):
        draw.line((i, 0, i, 384), "#a7aaa0")
        draw.line((0, i, 384, i), "#a7aaa0")
        draw.line((i+1, 0, i+1, 384), "#edece0")
        draw.line((0, i+1, 384, i+1), "#edece0")
    return image


@lru_cache
def falz():
    """Petrol standing seams with shallow facets, screw heads and a shadow at the hem."""
    image = Image.new("RGB", (256, 256), "#106564")
    d = ImageDraw.Draw(image)
    for x in range(0, 256, 32):
        d.rectangle((x, 0, x+4, 255), fill="#084a4d")
        d.rectangle((x+5, 0, x+7, 255), fill="#137572")
        d.line((x+8, 0, x+8, 255), fill="#42908a")
        for y in (16, 240):
            d.ellipse((x+14, y, x+16, y+2), fill="#84a59e")
    d.rectangle((0, 252, 255, 255), fill="#0d5958")
    return image


@lru_cache
def esche():
    image = Image.new("RGB", (384, 384), "#865735")
    d, rng = ImageDraw.Draw(image), Random(291)
    for x in range(0, 384, 32):
        d.rectangle((x+3, 0, x+31, 383), rng.choice(("#eab270", "#e2a966", "#efbf82")))
        d.rectangle((x+3, 0, x+6, 383), "#c3874c")
        d.line((x+31, 0, x+31, 383), "#ffe3aa", width=2)
        for _ in range(19):
            u, v = x+rng.randrange(7, 29), rng.randrange(-65, 383)
            d.line((u, v, u+1, v+47, u, v+88), rng.choice(("#d9a061", "#efc488")))
    return image


@lru_cache
def spiegelung():
    """Use only on the transoms. Clear lower lights remain real sight lines."""
    image = Image.new("RGB", (256, 128))
    d = ImageDraw.Draw(image)
    for y in range(128):
        d.line((0, y, 255, y), (79+y//2, 137+y//2, 154+y//2))
    for x, w in ((27, 19), (52, 5), (140, 46), (193, 13)):
        d.polygon(((x, 0), (x+w, 0), (x+w-47, 128), (x-47, 128)), "#afdbdd")
    d.line((0, 125, 255, 125), "#eaf7ed", 3)
    d.rectangle((0, 0, 255, 4), "#396472")
    return image


@lru_cache
def keramik():
    image = Image.new("RGB", (256, 256), "#f5eee0")
    d, rng = ImageDraw.Draw(image), Random(43)
    for y in range(0, 256, 32):
        for x in range(-32 if y % 64 else 0, 256, 64):
            d.rectangle((x+1, y+1, x+62, y+30), rng.choice(("#8dc6b7", "#96cebf", "#a9d8c6")))
            d.line((x+1, y+29, x+1, y+2, x+61, y+2), "#bee2d6", 2)
    return image
