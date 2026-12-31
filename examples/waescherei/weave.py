"""Warp and weft, patterned borders and a darn in a single lost sock."""

from functools import cache
from math import pi, sin

import numpy as np
from PIL import Image, ImageDraw

from paint import BRICK, CLAY, CORAL, GOLD, INK, IVORY, LINEN, MINT, SEA, TEAL, WHITE


def woven(image):
    """Alternate the raised thread at every crossing over the full colour pattern."""
    y, x = np.indices((image.height, image.width))
    thread = np.where((x//2 + y//2) % 2, x, y)
    tone = np.where(thread % 2, .95, 1.03) + .022*np.sin((x+y)*pi/8)
    return Image.fromarray((np.asarray(image) * tone[..., None]).clip(0, 255).astype("uint8"))


@cache
def linen():
    """Coral ticking, a chain of lozenges at the free end and double-stitched selvedges."""
    image = Image.new("RGB", (192, 384), IVORY)
    d = ImageDraw.Draw(image)
    for x in range(18, 188, 26):
        d.line((x, 0, x, 383), LINEN, 2)
    for y, h, colour in ((8, 3, CLAY), (16, 5, CORAL), (38, 29, CLAY), (60, 4, CORAL),
                         (66, 2, CLAY), (363, 6, CORAL), (372, 2, CLAY)):
        d.line((0, y, 191, y), colour, h)
    for x in range(0, 193, 24):
        d.polygon([(x-11, 38), (x, 28), (x+11, 38), (x, 48)], IVORY)
        d.polygon([(x-5, 38), (x, 34), (x+5, 38), (x, 42)], CLAY)
    for x in (4, 187):
        d.line((x, 0, x, 383), LINEN, 4)
        for y in range(0, 383, 6):
            d.line((x, y, x, y+3), WHITE, 2)
    return woven(image)


@cache
def knit():
    """The heel sits at three quarters of the way around the knitted tube."""
    image = Image.new("RGB", (240, 112), TEAL)
    d = ImageDraw.Draw(image)
    for y in range(0, 113, 14):
        for x in range(36, 185, 16):
            d.line(((x-5, y-3), (x, y+3), (x+5, y-3)), SEA, 2)
    d.rectangle((0, 0, 36, 111), CORAL)
    d.ellipse((91, 61, 153, 107), CORAL)
    for x in range(111, 130, 4):
        d.line((x, 69, x+3, 83), BRICK, 2)
    for y in range(71, 84, 3):
        d.line((109, y, 134, y-2), GOLD, 1)
    for x, w, colour in ((43, 3, IVORY), (162, 5, MINT), (175, 9, IVORY), (187, 4, CORAL)):
        d.line((x, 0, x, 111), colour, w)
    for y in range(0, 112, 4):
        d.line((192, y, 223, y), SEA, 2)
    d.rectangle((224, 0, 239, 111), INK)
    return woven(image)
