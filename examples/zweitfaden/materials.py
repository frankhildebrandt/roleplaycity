"""Linen, reclaimed boards and old paint for the shop on Kanalweg."""

from functools import cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw

INK, FIR, JADE, MINT = "#193634", "#255951", "#478373", "#a6bd9f"
PAPER, IVORY, SAND = "#f4e3bf", "#fff4d9", "#d9b685"
HONEY, OAK, WALNUT, COAL = "#d49959", "#ac6840", "#663d30", "#302e30"
CORAL, WINE, GOLD, SLATE = "#ce5945", "#813e46", "#e7ae4c", "#405669"
DENIM, SKY, LILAC, PLUM = "#4c6a93", "#8cb4bc", "#a48bb1", "#584562"
CLOTH = (WINE, SKY, GOLD, JADE, LILAC, CORAL, DENIM, MINT, PLUM, SAND)


@cache
def boards():
    """Stagger six lengths of floorboards and grain across a seamless repeat."""
    y, x = np.indices((384, 384))
    plank = x // 32
    u = (y + (plank * 5 % 6) * 64) % 384
    fibre = x + 1.5*np.sin(y*np.pi/96 + x/7) + .6*np.sin((y+x)*np.pi/24)
    value = 5*np.sin(fibre*1.7) + 4*np.sin(fibre*.42)
    value += np.random.default_rng(42).integers(-14, 14, 12)[plank]
    value[(x % 32 == 0) | (u == 0)] -= 50
    value[(x % 32 == 1) | (u == 1)] += 8
    return Image.fromarray(([186, 128, 83] + value[..., None]*[1, .84, .64]).astype("uint8"))


@cache
def window():
    """Bake the brick bond, reveals and sky into one tile for all four upper floors."""
    tile = Image.new("RGB", (384, 320), "#cfac8b")
    d, rng = ImageDraw.Draw(tile), Random(27)
    for row in range(32):
        for col in range(-1, 16):
            x, y = 24*col + row % 2*12, row*10
            shade = rng.randint(-13, 12)
            d.rectangle((x, y, x+22, y+8), (165+shade, 85+shade, 62+shade))
    d.rectangle((90, 51, 294, 254), WALNUT)
    d.rectangle((96, 55, 288, 246), SAND)
    d.rectangle((107, 60, 277, 238), IVORY)
    for x in (115, 196):
        for top, bottom in ((68, 109), (118, 230)):
            for y in range(top, bottom+1):
                d.line((x, y, x+72, y), (65-y//9, 94-y//8, 109-y//8))
            d.polygon([(x+3, bottom), (x+72, top+4), (x+72, top+19), (x+14, bottom)], "#587080")
            d.line((x, bottom, x, top, x+72, top), INK, 4)
    d.rectangle((83, 242, 301, 255), PAPER)
    d.rectangle((88, 255, 296, 263), WALNUT)
    d.rectangle((92, 48, 292, 59), PAPER)
    d.polygon([(176, 38), (208, 38), (204, 67), (180, 67)], IVORY)
    return tile
