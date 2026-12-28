"""Paint, exposed wood and woven willow shared by the street furniture and stalls."""

from functools import cache

import numpy as np
from PIL import Image, ImageColor, ImageDraw

from examples.cafe.schrift import font

INK, IRON, ZINC, SILVER = "#16262F", "#2B454A", "#789095", "#C8D1CF"
TEAL, SEA, MINT, NAVY = "#145052", "#247D7C", "#65C6AB", "#204466"
BRASS, GOLD, CREAM, WHITE = "#BD8849", "#F8B448", "#F8ECCC", "#F6F5E9"
CEDAR, OAK, HONEY, LEATHER = "#8E5632", "#B07141", "#DA9F61", "#874128"
POPPY, RED, RUBBER = "#F65A39", "#C83E32", "#1C2023"


def lettering(draw, at, words, size, colour, width, style="sans"):
    """Fit the visible ink on each board, preserving accents and currency marks."""
    face = font(size, style)
    if face.getlength(words) > width:
        face = font(max(1, int(size*width/face.getlength(words))), style)
    a, b, c, d = face.getbbox(words)
    draw.text((round(at[0]-(a+c)/2), round(at[1]-(b+d)/2)), words, colour, face)


@cache
def wood(colour, seed=1, upright=False):
    """Warp long fibres around a knot, with a few pale streaks from the weather."""
    y, x = np.indices((48, 240))
    cx, cy = 59 + 34*seed, 12 + seed*7
    wave = y + 1.9*np.sin(x*.061+seed) + .75*np.sin(.18*x+.23*y)
    knot = np.hypot((x-cx)*.28, wave-cy)
    grain = wave + 5*np.sign(wave-cy)*np.exp(-knot*.18)
    detail = 4*np.sin(.62*grain) + 4*np.sin(1.7*grain) + 2*np.sin(2.7*grain)
    detail -= 38*np.exp(-knot*.34)
    detail += 6 * (np.sin(x*.093 + grain*7.7) > .89)
    rgb = np.asarray(ImageColor.getrgb(colour)) + detail.round()[..., None]
    image = Image.fromarray(rgb.clip(0, 255).astype("uint8"))
    return image.transpose(Image.Transpose.ROTATE_90) if upright else image


@cache
def willow():
    """Draw alternating over-and-under reeds and a braided lip."""
    image = Image.new("RGB", (432, 96), "#724329")
    d = ImageDraw.Draw(image)
    for x in range(0, 432, 12):
        d.rectangle((x+3, 0, x+8, 95), OAK)
        d.line((x+5, 0, x+5, 95), "#F2BC78", 2)
    for row in range(16):
        y = 6*row
        for x in range(row%2*12-24, 432, 24):
            d.rounded_rectangle((x-3, y, x+14, y+5), 2, "#BF813E")
            d.line((x-1, y+1, x+12, y+1), "#F7CA86", 2)
            d.line((x, y+3, x+11, y+3), "#D69C55")
    for y in (0, 89):
        d.rectangle((0, y, 431, y+6), CEDAR)
        for x in range(-9, 432, 9):
            d.line((x, y+5, x+6, y+1), HONEY, 5)
            d.line((x, y+4, x+6, y), "#FFD99F", 2)
    return image
