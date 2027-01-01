"""Amber glass, celadon paint and patterned tiles for the pharmacy on Nordwall."""

from functools import cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw

from examples.finish import Finish

AMBER, UMBER, BARK = "#5b3413", "#3d230f", "#2a1a10"
CELADON, MOSS, FOREST = "#a8cfc0", "#6f9f8f", "#2f5a4f"
CREAM, LINEN, PLASTER = "#fbf1da", "#efe2c4", "#dfe2d0"
OAK, HONEY, BRASS, IRON = "#8d5a30", "#b9824a", "#d3a24a", "#2e302f"
SLATE, COPPER, WHITE, STEEL = "#4c5863", "#6fa596", "#f5f6f1", "#aeb8ba"
GLASS, GLOSS = "#6e3b12", "#7d451a"
RUST, INK = "#b4532f", "#33261c"

FINISHES = {
    BRASS: Finish(.28, 1), IRON: Finish(.5, .6), STEEL: Finish(.34, .9), COPPER: Finish(.55, .4),
    GLASS: Finish(.12), GLOSS: Finish(.12), WHITE: Finish(.3), OAK: Finish(.5), HONEY: Finish(.5),
    AMBER: Finish(.42), UMBER: Finish(.45), SLATE: Finish(.66),
}


@cache
def tiles():
    """Two by two encaustic tiles: an amber star in celadon corners. Dark joints give the relief."""
    size = 128
    sheet = Image.new("RGB", (2*size, 2*size), LINEN)
    d = ImageDraw.Draw(sheet)
    for i in range(2):
        for j in range(2):
            x, y = i*size, j*size
            d.rectangle((x+2, y+2, x+size-3, y+size-3), "#eadfc6" if (i+j) % 2 else "#e4d7bb")
            for cx in (x, x+size):
                for cy in (y, y+size):
                    box = (max(x+2, cx-38), max(y+2, cy-38), min(x+size-3, cx+38), min(y+size-3, cy+38))
                    d.rectangle(box, MOSS)
                    box = (max(x+2, cx-26), max(y+2, cy-26), min(x+size-3, cx+26), min(y+size-3, cy+26))
                    d.rectangle(box, CELADON)
            c, r = size/2, 40
            d.polygon([(x+c, y+c-r), (x+c+13, y+c-13), (x+c+r, y+c), (x+c+13, y+c+13),
                       (x+c, y+c+r), (x+c-13, y+c+13), (x+c-r, y+c), (x+c-13, y+c-13)], AMBER)
            d.ellipse((x+c-9, y+c-9, x+c+9, y+c+9), LINEN)
    for k in range(0, 2*size, size):
        d.rectangle((k-1, 0, k+1, 2*size), "#8c7f69")
        d.rectangle((0, k-1, 2*size, k+1), "#8c7f69")
        d.line((2*size-1, 0, 2*size-1, 2*size), "#8c7f69")
        d.line((0, 2*size-1, 2*size, 2*size-1), "#8c7f69")
    return sheet


@cache
def boards():
    """Staggered oak planks with a seamless grain."""
    y, x = np.indices((256, 256))
    plank = x // 32
    u = (y + (plank * 3 % 4) * 64) % 256
    fibre = x + 1.6*np.sin(y*np.pi/64 + plank) + .5*np.sin((x+y)*np.pi/16)
    value = 5*np.sin(fibre*1.5) + 4*np.sin(fibre*.5)
    value += np.random.default_rng(17).integers(-13, 13, 8)[plank]
    value[(x % 32 == 0) | (u == 0)] -= 46
    return Image.fromarray(np.clip([166, 112, 66] + value[..., None]*[1, .84, .62], 0, 255).astype("uint8"))


@cache
def upper():
    """One storey of celadon plaster around a tall sash window with amber shutters."""
    art = Image.new("RGB", (320, 300), PLASTER)
    d, rng = ImageDraw.Draw(art), Random(11)
    for _ in range(900):
        x, y, s = rng.randrange(320), rng.randrange(300), rng.randint(-5, 5)
        d.rectangle((x, y, x+rng.randint(2, 9), y+1), (221+s, 224+s, 206+s))
    d.rectangle((0, 288, 320, 300), CELADON)
    d.rectangle((0, 286, 320, 288), MOSS)
    d.rectangle((104, 50, 216, 246), CREAM)
    d.rectangle((98, 40, 222, 54), CREAM)
    d.polygon([(98, 40), (160, 22), (222, 40)], CREAM)
    d.polygon([(118, 37), (160, 26), (202, 37)], CELADON)
    d.rectangle((94, 246, 226, 256), CREAM)
    d.rectangle((94, 256, 226, 259), MOSS)
    for x in (113, 163):
        for top, bottom in ((60, 104), (110, 238)):
            for y in range(top, bottom+1):
                d.line((x, y, x+44, y), (62+(bottom-y)//8, 84+(bottom-y)//7, 92+(bottom-y)//6))
            d.polygon([(x+2, bottom), (x+40, top+3), (x+44, top+18), (x+16, bottom)], "#8199a1")
    for x in (64, 220):
        d.rectangle((x, 56, x+36, 244), AMBER)
        d.rectangle((x+35, 56, x+36, 244), UMBER)
        for y in range(64, 238, 8):
            d.line((x+5, y, x+31, y), UMBER, 2)
        d.rectangle((x+3, 146, x+33, 152), AMBER)
    return art
