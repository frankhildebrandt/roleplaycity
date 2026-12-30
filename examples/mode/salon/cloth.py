"""Printed seams, lapels and colour blocking, drawn in garment space."""

from functools import cache

import numpy as np
from PIL import Image, ImageColor, ImageDraw

from branding import mark
from houses import COAL, CREAM, GOLD, COAST, SILK


def shade(colour, multiplier):
    return tuple(min(255, round(v*multiplier)) for v in ImageColor.getrgb(colour))


@cache
def sleeve(style, colour, trim):
    """Keep stripes on the cloth as the elbow bends."""
    sheet = Image.new("RGB", (32, 256), colour)
    d = ImageDraw.Draw(sheet)
    if style == "shirts":
        for y in range(31, 243, 25):
            d.rectangle((0, y, 32, y+8), CREAM)
    else:
        for y in (90, 114):
            d.rectangle((0, y, 32, y+12), trim)
    return sheet


def lapels(d, ink, formal, double):
    """Draw the shirt and notched lapels inside the jacket opening."""
    d.polygon([(76, 0), (180, 0), (128, 132)], CREAM)
    for s in (-1, 1):
        def points(*pairs):
            return [(128+s*x, y) for x, y in pairs]
        d.polygon(points((36, 0), (68, 34), (46, 41), (71, 48), (0, 139)), ink)
        d.line(points((65, 49), (0, 139)), shade(CREAM, .8), width=1)
        if formal:
            d.polygon(points((0, 31), (21, 21), (21, 43)), COAL)
    d.line((128, 133, 128, 255), fill=ink, width=2)
    for x in (100, 156) if double else (128,):
        for y in (144, 176, 208):
            d.ellipse((x-4, y-4, x+4, y+4), GOLD if double else ink)
    d.polygon([(164, 83), (172, 73), (177, 80), (189, 74), (196, 85)], CREAM)
    d.line((161, 85, 197, 85), fill=ink, width=5)


def outerwear(d, style, colour, seam):
    if style == "parka":
        d.polygon([(0, 0), (256, 0), (256, 56), (128, 85), (0, 56)], COAST.ink)
        d.line((0, 64, 128, 93, 256, 64), fill=CREAM, width=5)
        mark(d, COAST, 175, 40, 17)
    if style == "fleece":
        for y in range(44, 244, 30):
            d.line((0, y, 256, y), fill=seam, width=4)
            d.line((0, y+3, 256, y+3), fill=shade(colour, 1.14), width=2)
        d.rectangle((145, 47, 197, 96), COAST.ink)
        mark(d, COAST, 171, 71, 14)
    d.line((128, 0, 128, 256), fill=COAL, width=8)
    d.line((128, 0, 128, 256), fill=CREAM, width=2)
    d.rectangle((124, 26, 132, 43), GOLD)
    for x, s in ((60, 1), (196, -1)):
        d.line((x, 201, x+s*29, 151), fill=seam, width=8)
        d.line((x, 200, x+s*29, 150), fill=CREAM, width=2)


def weave(sheet, style, colour):
    """Put the weave under the print so buttons and contrast stitching stay crisp."""
    y, x = np.indices((sheet.height, sheet.width))
    if style in ("anzug", "mantel"):
        diagonal = np.where(x % 16 < 8, x, -x)
        tone = np.where((y + diagonal) % 6 < 2, 6, -2)
        if style == "anzug":
            tone[x % 16 == 0] = 15
    elif style in ("kleider", "blazer"):
        tone = 6*np.cos(x*np.pi/16) + 2*((x+y) % 3-1)
    else:
        tone = np.where((x % 8 == 0) | (y % 8 == 0), -6, 1)
    rgb = np.asarray(sheet)
    fabric = (rgb == ImageColor.getrgb(colour)).all(axis=2)
    pixels = rgb + (tone * fabric)[..., None]
    return Image.fromarray(pixels.clip(0, 255).astype("uint8"))


@cache
def fabric(style, colour, *, hanging=False, folded=False):
    """Share one illustration between a hanging sample and a wraparound mannequin UV."""
    sheet = Image.new("RGB", (512, 256), colour)
    image = Image.new("RGB", (256, 256), colour)
    d = ImageDraw.Draw(image)
    seam = shade(colour, .68)
    if style == "shirts":
        for y in range(32, 235, 27):
            d.rectangle((0, y, 256, y+9), CREAM)
        d.ellipse((99, -25, 157, 26), seam)
    elif style == "denim":
        for x in (37, 127, 219):
            d.line((x, 0, x, 256), fill=GOLD, width=2)
        for x in (81, 175):
            d.rectangle((x-26, 68, x+26, 118), seam, GOLD, 2)
            d.polygon([(x-26, 69), (x+26, 69), (x, 88)], colour)
        for y in range(39, 242, 34):
            d.ellipse((124, y-4, 132, y+4), GOLD)
    elif style in ("parka", "fleece"):
        outerwear(d, style, colour, seam)
    elif style == "kleider":
        for j in range(6):
            for i in range(5):
                mark(d, SILK, 23 + i*53 + (j % 2)*19, 20 + j*43, 9)
        d.polygon([(75, 0), (156, 0), (100, 98)], CREAM)
        d.line((160, 0, 91, 109), fill=seam, width=4)
        if hanging:
            d.rectangle((0, 97, 256, 107), seam)
    elif style == "college":
        d.polygon([(40, 41), (216, 41), (128, 112)], CREAM)
        d.polygon([(46, 41), (210, 41), (128, 98)], "#eca842")
        d.polygon([(46, 41), (210, 41), (128, 77)], colour)
        d.line((128, 0, 128, 256), fill=seam, width=7)
        for y in range(29, 240, 32):
            d.ellipse((124, y-4, 132, y+4), CREAM)
        for x, s in ((61, 1), (195, -1)):
            d.line((x, 204, x+s*33, 155), fill=CREAM, width=7)
    else:
        lapels(d, seam, style == "anzug" and hanging, style != "anzug")
    d.line((0, 247, 256, 247), fill=seam, width=2)
    if style in ("shirts", "fleece"):
        for y in range(32 if style == "shirts" else 44, 244, 27 if style == "shirts" else 30):
            ImageDraw.Draw(sheet).rectangle((0, y, 512, y+8 if style == "shirts" else y+3),
                                           CREAM if style == "shirts" else seam)
    sheet.paste(image, (128, 0))
    woven = ("anzug", "mantel", "kleider", "blazer") if hanging else ("anzug", "mantel", "parka", "fleece")
    if not folded and style in woven:
        sheet = weave(sheet, style, colour)
    if folded:
        return sheet.resize((192, 112), Image.Resampling.LANCZOS)
    return sheet
