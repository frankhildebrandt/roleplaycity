"""Reflections on the cabinet doors and illuminated cycle displays."""

from functools import cache

from PIL import Image, ImageDraw

from paint import AQUA, CLAY, GLASS, GOLD, INK, LINEN, MINT, OIL, SLATE, STEEL, TIN, WHITE
from signs import text


@cache
def wash(program="BAUMWOLLE"):
    return timer(program, "00:32", MINT)


@cache
def ready():
    return timer("TÜR OFFEN", "BEREIT", MINT)


@cache
def dry(program="SCHRANKTROCKEN"):
    return timer(program, "00:18", GOLD)


def timer(program, remaining, ink):
    image = Image.new("RGB", (256, 96), INK)
    d = ImageDraw.Draw(image)
    text(d, (128, 22), program, 19, WHITE, limit=236, weight=0)
    text(d, (128, 62), remaining, 46, ink, weight=1)
    return image


def glass():
    image = Image.new("RGB", (256, 256), INK)
    d = ImageDraw.Draw(image)
    for r in range(126, 0, -1):
        d.circle((128, 128), r, (14 + r // 5, 39 + r // 4, 53 + r // 3))
    return image


def reflections(image, *, sealed=False):
    d = ImageDraw.Draw(image)
    if sealed:
        for r, colour in ((122, OIL), (118, STEEL), (115, GLASS)):
            d.circle((128, 128), r, outline=colour, width=2)
    d.arc((15, 15, 241, 241), 206, 298, TIN, 10)
    d.arc((31, 31, 225, 225), 211, 267, GLASS, 13)
    d.arc((17, 17, 239, 239), 21, 86, AQUA, 4)
    return image


@cache
def empty():
    return reflections(glass())


@cache
def wet():
    image = glass()
    d = ImageDraw.Draw(image)
    for x, y, colour in ((89, 169, GLASS), (173, 183, STEEL), (118, 206, GLASS)):
        d.ellipse((x - 55, y - 28, x + 55, y + 28), colour)
        d.arc((x - 48, y - 19, x + 42, y + 25), 204, 325, TIN, 6)
    for x, y, r in ((172, 127, 13), (152, 108, 6), (199, 101, 9), (101, 145, 7), (123, 123, 4)):
        d.circle((x, y), r, outline=STEEL, width=3)
    return reflections(image, sealed=True)


@cache
def warm():
    image = glass()
    d = ImageDraw.Draw(image)
    d.arc((19, 19, 237, 237), 318, 24, GOLD, 5)
    for x, y, paint, shadow in ((80, 148, CLAY, OIL), (178, 164, STEEL, SLATE), (103, 197, LINEN, STEEL)):
        d.rounded_rectangle((x - 65, y - 27, x + 58, y + 43), 29, fill=paint)
        d.line([(x - 61, y + 13), (x - 39, y + 18), (x + 7, y + 9), (x + 42, y + 13)], shadow, 6)
        d.arc((x - 41, y - 13, x + 12, y + 26), 180, 298, TIN, 4)
    return reflections(image, sealed=True)
