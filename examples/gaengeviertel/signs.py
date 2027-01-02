"""Fictional businesses, an illustrated junction board and a double-sided wharf shingle."""

from functools import lru_cache, partial
from math import cos, pi, sin
from random import Random

from PIL import Image, ImageDraw, ImageFont

from surfaces import (BEAM, BRASS, CREAM, IRON, OAK, PETROL, TAR, WINE, ZINC)


def text(draw, xy, label, size, colour, weight=0):
    font = ImageFont.load_default(size=size)
    plain = label.translate(str.maketrans("ÄÖÜ", "AOU"))
    l, t, r, b = font.getbbox(plain)
    x, y = xy[0]-(r+l)/2, xy[1]-(t+b)/2
    draw.text((x, y), plain, fill=colour, font=font, stroke_width=weight)
    for i, glyph in enumerate(label):
        if glyph in "ÄÖÜ":
            mid = x+font.getlength(plain[:i])+font.getlength(plain[i])/2
            for sign in (-1, 1):
                draw.circle((mid+sign*size*.116, y+t-size*.123), size*.058, colour)


def age(image, count):
    rng = Random(134)
    draw = ImageDraw.Draw(image, "RGBA")
    w, h = image.size
    for _ in range(count):
        x, y = rng.randrange(w), rng.randrange(h)
        draw.line((x, y, x+rng.randint(1, 13), y+rng.randint(-2, 1)), (225, 203, 160, 76), 1)
    return image.quantize(64, method=Image.Quantize.MEDIANCUT)


def gull(draw, x, y, scale, colour):
    wing = [(-66, -8), (-44, -11), (-19, -6), (0, 3), (30, -13), (55, -17),
            (68, -15), (43, -9), (23, -1), (0, 14), (-22, 1), (-44, -5)]
    draw.polygon([(x+u*scale, y+v*scale) for u, v in wing], colour)


@lru_cache
def guide():
    image = Image.new("RGB", (512, 448), PETROL)
    d = ImageDraw.Draw(image)
    d.rectangle((8, 8, 503, 439), outline=BRASS, width=3)
    d.ellipse((137, 36, 375, 274), "#E49354")
    for x, y, w in ((28, 152, 72), (105, 179, 80), (189, 147, 63), (256, 169, 80),
                    (341, 136, 68), (414, 170, 67)):
        d.polygon([(x, 240), (x, y+31), (x+w//2, y), (x+w, y+31), (x+w, 240)], TAR)
        for u in (-11, 11):
            d.rectangle((x+w/2+u-5, y+44, x+w/2+u+4, y+58), CREAM)
    for i in range(3):
        d.line([(x, 251+i*14+4*sin(x*pi/36)) for x in range(24, 488)], ZINC, 5)
    gull(d, 227, 108, 1.17, CREAM)
    gull(d, 368, 86, .59, CREAM)
    for sign, label, y in ((-1, "SEILERHOF", 327), (1, "ZINKHOF", 393)):
        text(d, (256, y), label, 44, CREAM, 1)
        tip = 256+218*sign
        d.line((tip, y, tip-sign*59, y), BRASS, 8)
        d.line((tip-sign*22, y-18, tip, y, tip-sign*22, y+18), BRASS, 8)
    return age(image, 1580)


@lru_cache
def enamel(line, foot, colour):
    image = Image.new("RGB", (832, 160), colour)
    d = ImageDraw.Draw(image)
    for edge, width in ((6, 4), (13, 1)):
        d.rectangle((edge, edge, 831-edge, 159-edge), outline=BRASS, width=width)
    for x in (74, 758):
        d.ellipse((x-42, 38, x+42, 122), outline=BRASS, width=3)
        gull(d, x, 82, .54, CREAM)
    text(d, (416, 62), line, min(76, 860//len(line)), CREAM, 2)
    text(d, (416, 122), foot, 26, BRASS, 1)
    return age(image, 851)


def plaque(m, image, w, h, frame=IRON):
    m.framed(frame, (0, -.046, h/2), (w, .092, h), image, (w-.072, h-.064), .01)
    if m.near:
        m.box(BEAM, (0, -.049, h+.033), (w+.057, .142, .066))
    if m.fine:
        for x in (-w/2+.065, w/2-.065):
            for z in (.081, h-.081):
                m.disc(BRASS, (x, -.096, z), .017, .014, "+y", 10)


def banner(m, name, subtitle, colour, width):
    plaque(m, partial(enamel, name, subtitle, colour), width, width/5+.04)


def quarters(m):
    banner(m, "GÄNGEVIERTEL", "D I E   H Ö F E    /    1 8 9 6", PETROL, 3.48)


def ropewalk(m):
    banner(m, "ALTE SEILEREI", "Z U M   L E T Z T E N   K N O T E N", WINE, 4.034)


def tinsmith(m):
    banner(m, "BLECHWERK", "Z I N K    /    F A L Z    /    L O T", "#283E4C", 4.29)


def directions(m):
    plaque(m, guide, 2.48, 2.17, OAK)


@lru_cache
def whale():
    image = Image.new("RGB", (384, 218), "#143C40")
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((5, 5, 378, 212), 22, outline=BRASS, width=4)
    draw.ellipse((83, 44, 277, 136), CREAM)
    draw.polygon([(137, 50), (74, 63), (48, 31), (54, 72), (38, 101),
                  (80, 84), (147, 117)], CREAM)
    draw.ellipse((245, 76, 258, 89), PETROL)
    draw.arc((248, 64, 294, 108), 50, 158, PETROL, 4)
    draw.arc((173, 23, 194, 66), 188, 346, BRASS, 5)
    draw.arc((194, 19, 220, 61), 178, 341, BRASS, 5)
    text(draw, (192, 172), "B L A U W A L", 35, BRASS, 1)
    return age(image, 350)


def bracket(m):
    """The mounting plate faces -X. Both faces can be read from either end of the lane."""
    m.framed(IRON, (.846, 0, .344), (1.187, .094, .68), whale, (1.12, .613), .016, both=True)
    m.box(TAR, (.034, 0, .85), (.068, .18, .86))
    m.box(IRON, (.8, 0, .94), (1.512, .079, .062))
    for x in (.382, 1.303):
        m.box(BRASS, (x, 0, .79), (.036, .039, .272))
    if m.near:
        m.rail(IRON, [(.036, 0, 1.216), (.558, 0, 1.219), (1.218, 0, .935)], .021, .133)
        m.oval(BRASS, (1.598, 0, .94), (.068, .061, .061))
    if m.fine:
        m.rail(BRASS, [(.397+.134*cos(i*pi/9), 0, 1.077+.118*sin(i*pi/9))
                       for i in range(17)], .012, sides=6)
