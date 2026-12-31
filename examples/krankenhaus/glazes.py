"""Albedo and linear roughness/metal maps shared by all three levels of each counter piece."""

from math import sin, tau
from random import Random

from PIL import Image, ImageColor, ImageDraw, ImageFilter


def bands(stops):
    """Interpolate colour and finish along the profile, keeping UV seams continuous."""
    paint = Image.new("RGB", (128, 128))
    finish = Image.new("RGB", paint.size, (255, 255, 0))
    rings = [(y, (*ImageColor.getrgb("#" + colour), rough, metal)) for y, colour, rough, metal in stops]
    for (a, first), (b, last) in zip(rings, rings[1:]):
        for y in range(a, b):
            t = (y + .5 - a) / (b - a)
            r, g, blue, rough, metal = (round(u + t * (v - u)) for u, v in zip(first, last))
            paint.paste((r, g, blue), (0, y, 128, y + 1))
            finish.paste((255, rough, metal), (0, y, 128, y + 1))
    return paint, finish


def bell():
    """Polish the button and skirt, leaving a little oxidation in the rolled seams."""
    paint, finish = bands([
        (0, "ffda89", 49, 252), (9, "f5c46b", 58, 252), (16, "a97035", 90, 233),
        (18, "604228", 103, 210), (20, "dce4e1", 50, 255), (24, "8f9ea1", 74, 255),
        (26, "473524", 134, 168), (30, "b37c3a", 97, 227), (37, "e1b05c", 78, 246),
        (53, "e9b65b", 75, 246), (72, "d6a049", 81, 242), (75, "b07a37", 106, 224),
        (78, "f3c86b", 59, 252), (81, "d49c45", 62, 249), (86, "634125", 124, 191),
        (91, "251f1a", 141, 101), (94, "102129", 121, 0), (101, "164250", 88, 0),
        (110, "123746", 77, 0), (116, "0b2637", 83, 0), (120, "151e23", 211, 0),
        (128, "1e272c", 230, 0),
    ])
    mask = Image.new("L", paint.size)
    d = ImageDraw.Draw(mask)
    rng = Random(1977)
    for y, spread, count in ((32, 3, 35), (73, 2, 45), (84, 2, 38), (51, 11, 24)):
        for _ in range(count):
            x, v = rng.randrange(128), y + rng.randint(-spread, spread)
            d.ellipse((x - 3, v - 1, x + 3, v + 1), rng.randint(32, 141))
    mask = mask.filter(ImageFilter.GaussianBlur(1.3))
    paint.paste("#705537", (0, 0, *paint.size), mask)
    finish.paste((255, 182, 91), (0, 0, *paint.size), mask)
    return paint.reduce((2, 1)), finish.reduce((4, 2))


def bouquet():
    """Pool a celadon glaze at the foot and reserve the lower half for the cut flowers."""
    paint, finish = bands([
        (0, "113c41", 122, 0), (3, "17474d", 93, 0), (7, "81c6b8", 65, 0),
        (10, "138580", 62, 0), (13, "126967", 72, 0), (17, "197d78", 74, 0),
        (31, "36a19b", 64, 0), (47, "1c827e", 78, 0), (55, "13585d", 71, 0),
        (58, "134750", 99, 0), (62, "b08968", 203, 0), (64, "836249", 204, 0),
    ])
    d, f = ImageDraw.Draw(paint), ImageDraw.Draw(finish)
    for x in range(128):
        a = tau * x / 128
        depth = round(3 * sin(a * 11) + 2 * sin(a * 23))
        for y in range(15, 55):
            r, g, b = paint.getpixel((x, y))
            v = depth + round(2 * sin(a * 5 + y * .2))
            d.point((x, y), (r + v, g + v, b + v))
    d.line((0, 11, 127, 11), "#e8ba6e", 2)
    d.line((0, 51, 127, 51), "#74b4a1")
    f.line((0, 11, 127, 11), (255, 75, 202), 2)
    f.rectangle((0, 64, 35, 127), (255, 159, 0))
    f.rectangle((36, 64, 127, 127), (255, 222, 0))
    for y in range(64, 128):
        t = (y - 64) / 64
        for x, tip, root in ((0, (119, 163, 97), (27, 86, 62)), (35, (255, 254, 234), (248, 200, 92)),
                             (67, (255, 240, 136), (246, 145, 19)), (99, (255, 187, 39), (120, 47, 5))):
            mix = min(1, t * 1.52) if x == 99 else t ** 2
            colour = tuple(round(u + mix * (v - u)) for u, v in zip(tip, root))
            d.line((x, y, x + 34, y), colour)
    d.line((18, 64, 18, 127), "#87b369", 2)
    d.rectangle((100, 111, 127, 127), "#749440")
    d.rectangle((100, 118, 127, 127), "#518046")
    for x in (51, 83):
        for i in (-8, -4, 0, 4, 8):
            d.line((x, 121, x + i, 80 + abs(i)), "#f3d37e" if x == 51 else "#fbbd37")
    petals = paint.crop((35, 65, 99, 125))
    paint.paste(petals.filter(ImageFilter.GaussianBlur(.72)), (35, 65))
    d.rectangle((109, 105, 121, 108), "#eea827")
    return paint, finish.reduce(2)
