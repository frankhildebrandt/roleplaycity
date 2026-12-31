"""Small repeating surfaces, glazed enamel, patinated metal and bleached timber."""

from functools import cache
from random import Random

from PIL import Image, ImageDraw

from examples.finish import Finish
from examples.speicher.finishes import oak

INK, OIL, SLATE = "#122c39", "#234355", "#425a62"
TEAL, SEA, AQUA, MINT = "#075562", "#137b80", "#50b5b6", "#a9dbcd"
LINEN, IVORY, WHITE = "#e9d8b7", "#fff1d2", "#fcfbef"
OAK, WALNUT = "#b16d42", "#68402e"
BRASS, GOLD = "#b98243", "#f7c574"
CORAL, CLAY, BRICK = "#e66a4a", "#b5503b", "#873c32"
STEEL, TIN, GLASS = "#7c939c", "#c0d0ce", "#38637a"


@cache
def clinker():
    """Continue the offset half-bricks across both ends of a 1.6 m repeat."""
    image = Image.new("RGB", (288, 288), "#b89578")
    d = ImageDraw.Draw(image)
    rng = Random(1977)
    for j in range(18):
        for i in range(6):
            colour = rng.choice(("#9f4133", "#ac503a", "#923f32", "#bc6141", "#a94430", "#833c36"))
            u, v = i * 48 - (j % 2) * 24, j * 16
            for x in (u, u + 288) if u < 0 else (u,):
                d.rounded_rectangle((x + 1, v + 1, x + 47, v + 15), 1, colour)
                d.line((x + 2, v + 1, x + 46, v + 1), "#cb7251")
                d.line((x + 2, v + 15, x + 46, v + 15), "#6e3428")
                d.line((x + 47, v + 2, x + 47, v + 14), BRICK)
    return image


@cache
def pantiles():
    """A rolled lip on each clay pan catches the sun on the south roof."""
    image = Image.new("RGB", (192, 192), BRICK)
    d = ImageDraw.Draw(image)
    rng = Random(78)
    for y in range(0, 192, 48):
        for x in range(0, 192, 32):
            d.rectangle((x, y, x + 31, y + 44), rng.choice(("#a84430", "#ab4834", "#b54e33", "#bb5338")))
            for dx, colour in enumerate(("#813328", "#8d382b", CLAY, "#ca6445", "#da7954", "#d46a48")):
                d.line((x + dx, y, x + dx, y + 45), colour)
            d.line((x + 7, y + 44, x + 30, y + 44), "#d96f4a")
    return image


@cache
def mosaic():
    """Put a dark blue diamond and a small amber centre at every other tile corner."""
    image = Image.new("RGB", (192, 192), "#a7aba2")
    d = ImageDraw.Draw(image)
    for x in range(0, 192, 48):
        for y in range(0, 192, 48):
            d.rectangle((x + 1, y + 1, x + 47, y + 47), "#e8e4d4")
    for x in (48, 144):
        for y in (48, 144):
            for r, c in ((17, MINT), (12, TEAL), (4, GOLD)):
                d.polygon([(x - r, y), (x, y - r), (x + r, y), (x, y + r)], c)
    return image


@cache
def worn_oak():
    """A split runs back from the brass patch. The old finish is paler where bundles slide."""
    image = oak().copy()
    d = ImageDraw.Draw(image)
    for x, y, length in ((79, 182, 38), (145, 174, 28), (180, 161, 17), (229, 187, 29), (276, 177, 19)):
        d.line((x, y, x + length, y - 2), "#d39564")
        d.line((x, y+1, x + length, y - 1), WALNUT)
    crack = [(186, 191), (183, 186), (182, 178), (170, 172), (171, 168), (158, 158)]
    d.line([(x-1, y) for x, y in crack], "#da9b6d")
    d.line(crack, WALNUT)
    d.line(((182, 178), (186, 172), (196, 166)), WALNUT)
    return image


FINISHES = {
    worn_oak: Finish(.71, depth=.75),
    clinker: Finish(.86, depth=1.15), pantiles: Finish(.7, depth=2),
    mosaic: Finish(.54, depth=.38), oak: Finish(.71, depth=.75),
    TIN: Finish(.32, .61), STEEL: Finish(.43, .64), BRASS: Finish(.35, .59),
    TEAL: Finish(.47), IVORY: Finish(.54), GLASS: Finish(.19, .23),
}
