"""Wattfein's enamel signs and a shirt floating over the tide."""

from functools import cache, partial
from math import cos, pi, sin

import greenware as gw
from PIL import Image, ImageDraw, ImageFont

from examples.glow import sign
from paint import AQUA, BRASS, GOLD, INK, IVORY, MINT, OIL, SEA, TEAL, WHITE


def text(d, at, words, size, colour, *, limit=None, weight=1):
    """Draw the umlaut dots explicitly because Pillow's bundled font only covers basic Latin."""
    plain = words.translate(str.maketrans("ÄÖÜ", "AOU"))
    font = ImageFont.load_default(size)
    if limit and font.getlength(plain) > limit:
        size = int(size * limit / font.getlength(plain))
        font = ImageFont.load_default(size)
    l, t, r, b = font.getbbox(plain)
    x, y = at[0] - (l + r) / 2, at[1] - (t + b) / 2
    d.text((x, y), plain, font=font, fill=colour, stroke_width=weight)
    for i, char in enumerate(words):
        if char in "ÄÖÜ":
            mid = x + font.getlength(plain[:i]) + font.getlength(plain[i]) / 2
            for s in (-1, 1):
                d.circle((mid + s * size * .123, y + t - size * .113), size * .061, colour)


@cache
def seal():
    image = Image.new("RGB", (384, 384), INK)
    d = ImageDraw.Draw(image)
    d.circle((192, 192), 184, TEAL, GOLD, width=7)
    d.circle((192, 192), 168, outline=MINT, width=3)
    d.polygon([(143, 102), (166, 98), (192, 118), (218, 98), (241, 102), (293, 144), (264, 184),
               (240, 168), (240, 235), (144, 235), (144, 168), (120, 184), (91, 144)], WHITE)
    d.polygon([(164, 99), (175, 137), (192, 118), (209, 137), (220, 99), (192, 115)], AQUA)
    for y in (144, 162, 180):
        d.circle((192, y), 3, TEAL)
    for y, colour in ((207, TEAL), (230, AQUA), (253, MINT)):
        wave = [(x, y + 8 * sin((x - 90) * pi / 48)) for x in range(81, 303)]
        d.polygon(wave + [(302, 282), (81, 282)], TEAL)
        d.line(wave, colour, width=13)
    for x, y, r in ((136, 72, 12), (94, 103, 8), (238, 68, 6), (276, 84, 16), (289, 193, 7)):
        d.circle((x, y), r, outline=IVORY, width=3)
    d.circle((192, 302), 8, GOLD)
    for s in (-1, 1):
        d.line((192 + s * 22, 302, 192 + s * 74, 302), GOLD, 3)
    return image


@cache
def lettering():
    image = Image.new("RGB", (1536, 288), INK)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((8, 8, 1527, 279), 18, TEAL, GOLD, 6)
    d.rounded_rectangle((19, 19, 1516, 268), 14, INK, MINT, 2)
    text(d, (768, 121), "W Ä S C H E R E I", 164, IVORY, limit=1350, weight=4)
    text(d, (768, 226), "W A T T F E I N", 57, GOLD, weight=1)
    for s in (-1, 1):
        d.line((768 + s * 256, 226, 768 + s * 601, 226), MINT, 4)
        for x, r in ((623, 6), (647, 10)):
            d.circle((768 + s * x, 226), r, GOLD)
    return image


def fascia(m):
    m.framed(INK, (0, -.096, .565), (5.99, .192, 1.13), sign(lettering), (5.86, 1.085), .021)
    if m.near:
        for x in (-2.47, 2.47):
            m.box(INK, (x, .31, .315), (.075, .64, .396))
        for h in (.014, 1.115):
            m.box(BRASS, (0, -.122, h), (6.06, .235, .053))
        if m.fine:
            for x in (-2.855, 2.855):
                for h in (.086, 1.044):
                    m.disc(GOLD, (x, -.198, h), .016, .022, "+y", 12)


def medallion(m):
    m.disc(BRASS, (0, -.078, .894), .894, .156, "+y", 56)
    m.panel(sign(seal), (0, -.16, .894), 1.725, 1.725, circle=True)
    if m.near:
        m.disc(INK, (0, -.075, .894), .933, .089, "+y", 60)


def blade(m):
    """A two-sided projecting sign, hung clear of the striped canopy."""
    m.box(INK, (0, -.864, 1.32), (.099, 1.8, .099))
    m.box(BRASS, (0, -.042, 1.14), (.157, .092, .735))
    m.disc(BRASS, (0, -1.11, .566), .566, .127, "+x", 48)
    for s in (-1, 1):
        m.panel(sign(seal), (.067 * s, -1.11, .566), 1.068, 1.068, (0, 0, 90 * s), circle=True)
        m.disc(INK, (0, -1.11 + s * .243, 1.175), .022, .285, sides=8)
    if m.near:
        m.rail(INK, [(0, -.063, .918), (0, -.497, 1.297)], .032)
        if m.fine:
            m.oval(GOLD, (0, -1.78, 1.32), (.082, .082, .082))


@cache
def label(words, colour):
    image = Image.new("RGB", (512, 108), colour)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((5, 5, 506, 102), 11, outline=IVORY, width=3)
    text(d, (256, 57), words, 60, WHITE, limit=449, weight=1)
    return image


def plaque(m, title, colour):
    m.framed(BRASS, (0, -.023, .185), (1.63, .046, .37), partial(label, title, colour), (1.59, .334), .007)
    if m.near:
        m.box(INK, (0, -.033, .374), (1.696, .102, .028))
        if m.fine:
            for x in (-.762, .762):
                m.disc(GOLD, (x, -.05, .185), .012, .012, "+y", 8)


def awning(m):
    """Scalloped sailcloth in alternating chalk and sea-green gores."""
    m.box(INK, (0, -.054, .82), (4.88, .122, .16))
    m.solid("cloth", (0, -.726, .536), (4.80, 1.46, .456))
    for i in range(-7, 8):
        x, colour = i * .32, IVORY if i % 2 else SEA
        m.box(colour, (x, -.719, .573), (.32, 1.51, .052), turn=(19, 0, 0))
        n = 8 if m.fine else 4 if m.near else 2
        lip = [(-.16 * cos(j * pi / n), .159 - .145 * sin(j * pi / n)) for j in range(n + 1)]
        m.put(colour, gw.loft([lip + [(.16, .341), (-.16, .341)]], .031, axis="-y", at=(x, -1.419, 0)))
    if m.near:
        m.disc(BRASS, (0, -1.42, .34), .033, 4.91, "+x", 12)
        for x in (-2.26, 2.26):
            m.rail(OIL, [(x, -.02, .10), (x, -1.389, .301), (x, -.02, .785)], .024)
            if m.fine:
                m.box(BRASS, (x, -.012, .45), (.101, .062, .791))
