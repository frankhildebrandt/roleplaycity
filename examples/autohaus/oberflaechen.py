"""Repeating colour maps and showroom finishes, baked into each object."""

from functools import lru_cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw

from examples.finish import Finish
from examples.restaurant.export import print_maps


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
    """Run the grain round a small knot and break the latewood up into short pores."""
    y, x = np.indices((256, 256))
    line = y + 1.7*np.sin(.028*x + .09*y) + .64*np.sin(.062*x - .23*y)
    knot = np.hypot((x-68)*.32, line-177)
    fibre = line + 4*np.tanh((line-177)/3)*np.exp(-knot*.13)
    pores = (.5 + .5*np.cos(2.27*fibre + .73*np.sin(.14*x)))**6
    tone = 4*np.sin(.63*fibre) + 3*np.cos(.21*line) - 7*pores - 29*np.exp(-knot*.47)
    rgb = [237, 180, 118] + np.rint(tone)[..., None]*[1, .91, .73]
    return Image.fromarray(rgb.astype("uint8")).quantize(32, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)


def worktop(m):
    """Keep satin oak, lacquer and brass distinct on both customer-facing worktops."""
    m.finishes = {
        "gold": Finish(.32, .81), "navy": Finish(.52), "petrol": Finish(.42),
        "white": Finish(.38), "ash": Finish(.51), "oak": Finish(.54), "cedar": Finish(.59),
    }
    m.images["eiche"] = oak()
    m.maps["eiche"] = print_maps(oak(), Finish(.49, depth=.22))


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
