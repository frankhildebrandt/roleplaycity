"""Entrance leaves, flush pocket sliders and a matched set of enamel letterboxes."""

from functools import lru_cache, partial
from math import cos, sin, tau

from PIL import Image, ImageDraw, ImageFont

from examples.cladding import open_box
from finishes import ASH, BRASS, GLASS, GOLD, INK, MILK, NAVY, TEAL, TIN, WHITE, timber
from houses import HOUSES

TEAK = partial(timber, (183, 118, 71), True)
PAINT = partial(timber, (36, 78, 99), True)


def entrance(m):
    at, size = (0, 0, 1.17), (1.552, .095, 2.34)
    m.solid("leaf", at, (1.56, .095, 2.34))
    m.framed(INK, at, size, PAINT, (1.386, 2.175), .011, both=True, tiles=(1.03, .81))
    for side in (-1, 1):
        m.disc(BRASS, (0, side*.059, 1.658), .307, .023, "+y", 32)
        m.disc(GLASS, (0, side*.075, 1.658), .251, .012, "+y", 32)
        if not m.near:
            continue
        m.box(BRASS, (0, side*.061, .138), (1.391, .027, .103))
        m.box(BRASS, (.604, side*.067, 1.016), (.091, .039, .287), .011)
        m.rail(GOLD, [(.604, side*.085, 1.101), (.604, side*.145, 1.101),
                      (.405, side*.145, 1.101)], .023, .031)
        if m.fine:
            m.box(WHITE, (-.076, side*.086, 1.705), (.021, .01, .252), turn=(0, 35, 0))
            m.box(MILK, (-.13, side*.087, 1.698), (.012, .012, .153), turn=(0, 35, 0))
            m.disc(INK, (.604, side*.09, .952), .018, .013, "+y", 10)
            for i in range(8):
                angle = tau*i/8
                m.disc(GOLD, (.277*cos(angle), side*.074, 1.658+.277*sin(angle)), .012, .01, "+y", 7)


def slider(m):
    at, size = (0, 0, 1.15), (1.18, .082, 2.30)
    m.solid("leaf", at, size)
    m.framed(NAVY, at, size, TEAK, (1.046, 2.156), .012, both=True)
    for side in (-1, 1):
        if m.near:
            m.box(INK, (-.431, side*.052, 1.093), (.089, .022, .44), .009)
            m.box(BRASS, (-.431, side*.069, 1.093), (.044, .014, .373), .006)
        if m.fine:
            for z in (.19, 1.95):
                m.box(ASH, (0, side*.05, z), (1.037, .018, .042))


@lru_cache
def addresses():
    image = Image.new("RGB", (192, 96*5), NAVY)
    d = ImageDraw.Draw(image)
    for i, h in enumerate(HOUSES.values()):
        y = 96*i
        d.rounded_rectangle((5, y+5, 186, y+90), 13, outline=WHITE, width=3)
        font = ImageFont.load_default(size=62)
        d.text((114, y+48), h.number, fill=WHITE, font=font, anchor="mm", stroke_width=1)
        d.polygon([(24, y+55), (48, y+22), (48, y+55)], fill=GOLD)
        d.polygon([(52, y+33), (65, y+55), (52, y+55)], fill=WHITE)
        d.polygon([(20, y+59), (68, y+59), (59, y+69), (28, y+69)], fill=WHITE)
    return image


def boxes(m, modern):
    """Fixed house numbers share one texture. The origin is the corresponding venue threshold."""
    for i, (h, centre) in enumerate(zip(HOUSES.values(), (-8.4, 0, 9.2, -4.5, 9.3), strict=True)):
        if h.modern != modern:
            continue
        x = centre+h.entry+(1.143, 1.143, -1.143, -1.143, 1.143)[i]
        m.put(INK, open_box((.454, .135, .227), "+y", at=(x, -.068, 1.604), window=(.424, .212)))
        m.panel(addresses, (x, -.1355, 1.604), .424, .212)
        part = m.parts[-1][1]
        part.uv0[:, 1] = (part.uv0[:, 1]+i)/5
        m.box(TEAL if not modern else INK, (x, -.105, 1.167), (.411, .21, .454), .018)
        if m.near:
            m.box(TIN, (x, -.118, 1.419), (.452, .226, .051), .014)
            m.box(INK, (x, -.216, 1.302), (.314, .016, .05))
        if m.fine:
            m.disc(BRASS, (x, -.224, 1.061), .028, .028, "+y", 10)
            m.box(WHITE, (x, -.219, 1.191), (.196, .018, .069))


def portal(m):
    """An asymmetrical glass light and a long bronze pull distinguish the larger homes."""
    at = (0, 0, 1.17)
    m.solid("leaf", at, (1.56, .095, 2.34))
    m.framed(INK, at, (1.552, .095, 2.34), TEAK, (1.418, 2.223), .01, both=True)
    for side in (-1, 1):
        m.box(INK, (-.436, side*.063, 1.25), (.251, .031, 1.87))
        m.box(GLASS, (-.436, side*.083, 1.25), (.183, .013, 1.794))
        if m.near:
            m.disc(BRASS, (.568, side*.127, 1.155), .022, 1.132, sides=12)
            for height in (.656, 1.65):
                m.disc(BRASS, (.568, side*.087, height), .021, .08, "+y", 12)
        if m.fine:
            for i in range(3):
                m.box(WHITE, (-.436, side*.094, .714+i*.512), (.18, .012, .026))
            m.box(INK, (.658, side*.064, 1.024), (.073, .033, .181), .011)
