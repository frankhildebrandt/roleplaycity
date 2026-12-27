"""Repeating albedo maps. No runtime noise, transparent surfaces or external images."""

from functools import lru_cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw


@lru_cache
def limestone(outdoor=False):
    rng = Random(31)
    image = Image.new("RGB", (512, 512), "#a5a9a4" if outdoor else "#b1b8b2")
    d = ImageDraw.Draw(image)
    h = 64 if outdoor else 128
    colours = ("#c1c5bf", "#bfc0b6", "#c5c6bf") if outdoor else ("#e6e1d6", "#e7e5df", "#e4e0d7")
    for j in range(512//h):
        for i in range(-1, 4):
            x, y = 128*i + (j % 2)*64*outdoor, h*j
            d.rectangle((x+1, y+1, x+126, y+h-2), fill=rng.choice(colours))
            d.line((x+2, y+h-3, x+2, y+2, x+125, y+2), fill="#e1dfd2" if outdoor else "#fff6e8")
            for _ in range(37):
                a, b = x+rng.randrange(4, 124), y+rng.randrange(4, h-4)
                d.line((a, b, a+rng.randrange(1, 3), b), fill=rng.choice(("#d2cebf", "#eae8db")))
    return image


@lru_cache
def cladding():
    image = Image.new("RGB", (256, 256), "#754537")
    d, rng = ImageDraw.Draw(image), Random(1962)
    for x in range(0, 256, 32):
        d.rectangle((x+3, 0, x+31, 255), fill=rng.choice(("#cc8551", "#d18b53", "#c77d45")))
        d.rectangle((x+2, 0, x+6, 255), fill="#a45b39")
        d.line((x+31, 0, x+31, 255), fill="#efb570", width=2)
        for _ in range(23):
            u, v = x+rng.randrange(8, 29), rng.randrange(256)
            d.line((u, v, u+1, v+rng.randrange(8, 64)), fill=rng.choice(("#dd9553", "#bf753d")))
    return image


@lru_cache
def brick():
    image = Image.new("RGB", (256, 256), "#edcbac")
    d, rng = ImageDraw.Draw(image), Random(61)
    for row in range(12):
        for i in range(-1, 4):
            x, y = i*64+32*(row % 2), round(row*256/12)
            c = rng.choice(("#ad503b", "#bb5e40", "#c86944", "#c57957", "#a94e37"))
            d.rectangle((x+1, y+1, x+62, y+19), fill=c)
            d.line((x+2, y+1, x+61, y+1), fill="#dc946b")
    return image


@lru_cache
def oak():
    image = Image.new("RGB", (256, 256), "#edb372")
    d, rng = ImageDraw.Draw(image), Random(102)
    for i in range(210):
        y = rng.randrange(256)
        x = rng.randrange(-83, 215)
        d.line((x, y, x+37, y+1, x+83, y), fill=rng.choice(("#f5c485", "#e2a76b", "#e5aa69")))
    return image


@lru_cache
def wheel_tracks():
    """Two tyre strips flank a softly shaded centre insert, even on an empty stage."""
    y, x = np.indices((384, 192))
    u, v = abs((x-95.5)/96), abs((y-191.5)/192)
    centre = np.clip((1-np.maximum(u, v))*3.8, 0, 1)
    base = np.array([202, 226, 218]) - centre[..., None]*[77, 75, 58]
    base += np.where(y % 6 == 0, -6, 0)[..., None]
    base[:, (u[0] > .63) & (u[0] < .86)] *= [.62, .78, .82]
    base[:, (u[0] > .94) & (u[0] < .965)] = [54, 152, 155]
    return Image.fromarray(base.astype("uint8"))
