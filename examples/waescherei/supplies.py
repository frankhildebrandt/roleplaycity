"""Care guide, refill jugs and a counter display matched to the collection tickets."""

from functools import cache
from math import pi, sin

from PIL import Image, ImageDraw

from examples.glow import screen
from paint import AQUA, BRASS, CORAL, GOLD, INK, IVORY, MINT, OIL, SEA, TEAL, TIN, WHITE
from signs import text


@cache
def receipt():
    image = Image.new("RGB", (432, 256), INK)
    d = ImageDraw.Draw(image)
    text(d, (216, 39), "W A T T F E I N", 36, GOLD)
    d.line((27, 74, 405, 74), SEA, 4)
    text(d, (216, 116), "ABHOLSCHEIN  042", 32, MINT, weight=0)
    text(d, (216, 189), "7,47 EUR", 59, WHITE)
    return image


def terminal(m):
    m.box(INK, (0, 0, .051), (.417, .364, .102), .018)
    m.disc(TEAL, (0, -.047, .165), .042, .165)
    m.framed(INK, (0, -.047, .357), (.437, .087, .274), screen(receipt), (.389, .23), .015, both=True)
    if m.near:
        m.box(BRASS, (0, -.047, .224), (.368, .098, .017))
        m.box(TIN, (0, .111, .124), (.362, .118, .041), .008)
        if m.fine:
            m.box(WHITE, (.074, .181, .055), (.087, .037, .008))
            for i in range(-4, 5):
                for j in range(3):
                    m.box(TEAL if i < 4 else CORAL, (i*.037, .074 + .033*j, .149), (.029, .028, .009))


@cache
def sorting():
    image = Image.new("RGB", (1024, 256), INK)
    d = ImageDraw.Draw(image)
    for i, (name, paint) in enumerate((("WEISS", WHITE), ("BUNT", CORAL), ("FEIN", AQUA))):
        x = i * 338 + 174
        d.rounded_rectangle((x - 158, 12, x + 158, 243), 12, outline=paint, width=4)
        d.line([(x-71, 52), (x-51, 142), (x+51, 142), (x+71, 52)], paint, 10)
        d.line([(u, 76 + 8*sin((u-x)*pi/30)) for u in range(x-60, x+61)], paint, 8)
        text(d, (x, 193), name, 48, paint)
    return image


def chart(m):
    m.framed(BRASS, (0, -.018, .424), (3.313, .04, .849), sorting, (3.27, .813), .007)
    if m.near:
        m.box(OIL, (0, -.013, .837), (3.36, .063, .033))
        if m.fine:
            for x in (-1.625, 1.625):
                m.disc(GOLD, (x, -.043, .029), .013, .011, "+y", 8)


@cache
def soft():
    return label("FEIN", TEAL)


@cache
def colour():
    return label("BUNT", CORAL)


def label(title, ink):
    image = Image.new("RGB", (160, 176), IVORY)
    d = ImageDraw.Draw(image)
    d.circle((80, 58), 44, fill=ink)
    d.line([(x, 58 + 7*sin((x-80)*pi/24)) for x in range(46, 115)], WHITE, 7)
    text(d, (80, 133), title, 36, INK)
    return image


def jug(m, blue=True):
    """The handle curves up from the shoulder to the neck with a real finger opening."""
    paint, lid = (AQUA, TEAL) if blue else (CORAL, IVORY)
    m.box(paint, (0, 0, .119), (.211, .143, .238), .037)
    m.box(paint, (-.044, 0, .24), (.123, .135, .12), .032)
    m.disc(lid, (-.047, 0, .319), .046, .063, sides=18)
    m.rail(paint, [(.092, 0, .155), (.105, 0, .301), (.006, 0, .301), (-.01, 0, .236)], .017, .033)
    if m.near:
        m.panel(soft if blue else colour, (0, -.073, .116), .135, .146)
        if m.fine:
            m.disc(IVORY, (-.047, 0, .297), .049, .014, sides=18)
