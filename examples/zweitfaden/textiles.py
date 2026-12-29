"""Small repeatable illustrations drawn in garment UVs, with wear, patches and hand stitching."""

from functools import cache
from math import cos, sin, tau
from random import Random

from PIL import Image, ImageColor, ImageDraw

from materials import CORAL, DENIM, FIR, GOLD, INK, IVORY, JADE, MINT, OAK, PAPER, SAND, SKY, WINE


def shade(colour, factor):
    return tuple(min(255, round(v*factor)) for v in ImageColor.getrgb(colour))


def patch(d, x, y, colour, w=34, h=42):
    d.rectangle((x, y, x+w, y+h), colour, INK)
    for u in range(x+3, x+w-2, 6):
        for v in (y+3, y+h-3):
            d.line((u, v, u+2, v), IVORY, 2)
    for v in range(y+5, y+h-5, 6):
        for u in (x+3, x+w-3):
            d.line((u, v, u, v+2), IVORY, 2)


def denim(d, colour):
    for x in (94, 129, 158, 191, 224, 257, 291):
        d.line((x, 0, x, 256), shade(colour, .68), 5)
        d.line((x-2, 0, x-2, 256), GOLD)
    for x in (155, 229):
        d.rectangle((x-19, 51, x+19, 101), shade(colour, .83), SAND, 2)
        d.polygon([(x-19, 52), (x+19, 52), (x, 72)], SKY, outline=INK)
        d.ellipse((x-3, 60, x+3, 66), GOLD)
    for y in range(34, 241, 32):
        d.ellipse((187, y-4, 195, y+4), GOLD, OAK)
    patch(d, 131, 171, CORAL)
    patch(d, 155, 195, FIR, 23, 24)
    patch(d, 19, 153, MINT, 47, 42)
    for i in range(4):
        d.line((217-i*3, 184+i*5, 251+i*3, 186+i*5), PAPER, 2)
    for side in (-1, 1):
        d.polygon([(192, 34), (192+24*side, 0), (192+44*side, 43)], SKY, outline=INK)


def flowers(d):
    for i in range(9):
        for j in range(6):
            x, y = 41*i+21*(j % 2), 46*j
            for k in range(5):
                u, v = x+cos(k*tau/5)*7, y+sin(k*tau/5)*7
                d.ellipse((u-5, v-5, u+5, v+5), IVORY if i % 2 else GOLD)
            d.ellipse((x-4, y-4, x+4, y+4), WINE)
            d.polygon([(x+7, y+12), (x+21, y+10), (x+19, y+17)], MINT)
    d.polygon([(129, 0), (254, 0), (168, 93)], PAPER)
    d.rectangle((0, 86, 384, 98), INK)
    d.rectangle((179, 84, 206, 100), outline=GOLD, width=4)
    patch(d, 213, 203, WINE, 37, 29)


def knit(d, colour):
    for i, paint in enumerate((INK, CORAL, IVORY, JADE, GOLD, WINE)):
        y = 36+i*25
        d.rectangle((0, y, 384, y+11), paint)
        for x in range(0, 386, 16):
            d.polygon([(x, y+12), (x+8, y+19), (x+16, y+12)], paint)
    d.ellipse((156, -31, 228, 24), shade(colour, .45), IVORY, 4)
    patch(d, 142, 175, DENIM, 37, 34)
    for x in range(0, 384, 6):
        d.line((x, 230, x, 256), shade(colour, .73), 2)


@cache
def cloth(cut, colour):
    image = Image.new("RGB", (384, 256), colour)
    d, random = ImageDraw.Draw(image), Random(81)
    if cut == "jeans":
        denim(d, colour)
    elif cut == "kleider":
        flowers(d)
    else:
        knit(d, colour)
    for y in (4, 247):
        d.line((0, y, 384, y), shade(colour, .68), 3)
        for x in range(0, 384, 9):
            d.line((x, y+2, x+4, y+2), PAPER, 1)
    for _ in range(640):
        x, y = random.randrange(384), random.randrange(256)
        if random.randrange(4) == 0:
            y = random.randrange(237, 256)
        c = IVORY if random.random() < .43 else shade(colour, .8)
        d.line((x, y, x+random.randrange(1, 6), y+1), c, 1)
    return image


@cache
def swatch(cut, colour):
    """Keep enough stitching for the angled pieces between the two full-size prints."""
    return cloth(cut, colour).resize((96, 64))


@cache
def rug():
    tile = Image.new("RGB", (384, 640), WINE)
    d = ImageDraw.Draw(tile)
    for i, paint in enumerate((FIR, PAPER, CORAL, GOLD, INK)):
        margin = i*6+4
        d.rectangle((margin, margin, 383-margin, 639-margin), outline=paint, width=5)
    for row in range(7):
        for col in range(4):
            x, y = 72+80*col, 68+84*row
            for r, shade in ((37, CORAL), (31, GOLD), (27, INK), (18, FIR), (11, PAPER)):
                d.polygon([(x-r, y), (x, y-r), (x+r, y), (x, y+r)], shade)
    for x in range(31, 370, 40):
        for y in range(100, 565, 84):
            d.line((x-6, y+8, x+6, y+8), GOLD, 2)
            d.line((x, y+2, x, y+14), GOLD, 2)
    return tile
