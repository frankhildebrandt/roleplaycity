"""Small repeatable finishes for painted clapboards, oiled timber, parquet and glazed tiles."""

from functools import lru_cache

import numpy as np
from PIL import Image

WHITE, LINEN, SAND, CLAY = "#FFFAEC", "#F5E9D1", "#E0C499", "#BD6241"
OAK, ASH, CHERRY, WALNUT = "#B97845", "#E3B477", "#924827", "#57372E"
NAVY, INK, SLATE, TIN = "#173B51", "#192C35", "#47616A", "#ABBFBB"
TEAL, SEA, MINT, FOAM = "#156265", "#4A9085", "#B6D7C6", "#DDE9DE"
BRASS, GOLD, CORAL, LEMON = "#D79A49", "#FFCA6A", "#E7734A", "#FFE6A5"
BLACK, GLASS, MILK = "#131F28", "#7499A3", "#FFFFE2"


def tinted(base, intensity):
    data = np.array(base) + intensity[..., None] * [1, .95, .82]
    return Image.fromarray(np.clip(data, 0, 255).astype("uint8"))


@lru_cache
def timber(colour, vertical=False):
    """Eight staggered joints with end grain and an eased, shadowed edge."""
    y, x = np.indices((192, 384))
    course = y // 24
    u = (x + (course * 144) % 384) % 384
    fibre = y + .8*np.sin(x*np.pi/48 + course) + .36*np.sin(x*np.pi/12 + y/7)
    value = 2*np.sin(fibre * 2.85) + 2.4*np.sin(fibre * .68)
    value += np.random.default_rng(77).uniform(-8, 8, 8)[course]
    value[(y % 24 == 0) | (u == 0)] -= 52
    value[y % 24 == 1] += 12
    value[y % 24 == 23] -= 18
    return tinted(colour, value.T if vertical else value)


@lru_cache
def tile():
    y, x = np.indices((192, 192))
    value = np.random.default_rng(45).normal(0, 4, (6, 6))[y//32, x//32]
    value[(x % 32 < 2) | (y % 32 < 2)] = -36
    value[(x % 32 == 2) | (y % 32 == 2)] += 8
    value[(np.abs(x % 32 - 16) + np.abs(y % 32 - 16)) < 5] -= 40
    return tinted((201, 220, 207), value)


@lru_cache
def parquet():
    """Short opposing runs of white oak laid in a herringbone repeat."""
    y, x = np.indices((256, 256))
    a, b = (x+y) % 256, (x-y) % 256
    u, v = a // 16, b // 16
    across = (u+v) % 8 < 4
    grain = np.where(across, b, a)
    seam = np.where(across, b % 16, a % 16)
    group = np.where(across, v, u+16) * 2 + ((u+v) % 16 // 8)
    value = np.random.default_rng(22).uniform(-12, 12, 64)[group]
    value += np.sin(grain*2.7)*3
    value[(seam == 0) | (((u+v) % 4 == 0) & (np.where(across, a, b) % 16 == 0))] -= 36
    return tinted((191, 139, 94), value)
