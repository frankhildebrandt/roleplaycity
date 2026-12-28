"""A harbour print, a knotted diamond rug and a deep three-seater."""

from functools import lru_cache

import numpy as np
from PIL import Image, ImageDraw

from finishes import ASH, BRASS, CLAY, CORAL, GOLD, INK, LINEN, NAVY, SEA, TEAL, WALNUT, WHITE


@lru_cache
def diamonds():
    image = Image.new("RGB", (432, 288), LINEN)
    d = ImageDraw.Draw(image)
    for y in range(0, 289, 48):
        for x in range(-48, 481, 48):
            x += y % 96 // 2
            for r, colour in ((23, CLAY), (16, CORAL), (12, LINEN), (7, NAVY)):
                d.polygon([(x-r, y), (x, y-r), (x+r, y), (x, y+r)], colour)
    for margin, colour, width in ((0, TEAL, 11), (11, GOLD, 4), (15, NAVY, 8), (23, LINEN, 4)):
        d.rectangle((margin, margin, 431-margin, 287-margin), outline=colour, width=width)
    data = np.array(image)
    data[::2] = data[::2]*.86
    data[:, ::4] = data[:, ::4]*.96
    return Image.fromarray(data)


def rug(m):
    body = m.box(CLAY, (0, 0, .005), (3.36, 2.24, .01), .003)
    m.top(body, diamonds)
    if m.near:
        for side in (-1, 1):
            m.box(WHITE, (side*1.698, 0, .004), (.036, 2.207, .008))
            if m.fine:
                for i in range(24):
                    m.box(LINEN, (side*1.754, (i-11.5)*.09, .003), (.076, .071, .006))


def sofa(m):
    """Three separate 80 cm seat pads above a recessed frame. The cushion tops sit at 48 cm."""
    m.solid("sofa", (0, .004, .448), (2.79, 1.008, .896))
    m.box(WALNUT, (0, 0, .07), (2.517, .826, .14), .021)
    m.box(ASH, (0, 0, .173), (2.742, .973, .066), .018)
    m.box(LINEN, (0, 0, .272), (2.776, .982, .132), .045)
    m.box(LINEN, (0, .377, .585), (2.772, .262, .494), .074)
    for x in (-.81, 0, .81):
        m.box(WHITE, (x, -.133, .409), (.796, .758, .142), .054)
        if m.near:
            m.box(WHITE, (x, .214, .695), (.786, .199, .495), .071, (-11, 0, 0))
            if m.fine:
                m.disc(ASH, (x, .116, .706), .021, .034, "+y", 12)
    for side in (-1, 1):
        m.box(LINEN, (side*1.305, -.125, .494), (.184, .742, .312), .047)
        if m.near:
            m.box(TEAL if side > 0 else CORAL, (side*1.032, -.001, .679),
                  (.406, .187, .418), .065, (-18, side*14, 0))
        if m.fine:
            m.disc(BRASS, (side*1.032, -.091, .67), .025, .04, "+y", 10)


@lru_cache
def harbour():
    """A small island print, drawn directly on the texture at build time."""
    image = Image.new("RGB", (512, 288), "#F3B464")
    d = ImageDraw.Draw(image)
    d.ellipse((287, 36, 421, 170), WHITE)
    d.polygon([(0, 120), (60, 109), (125, 141), (291, 130), (449, 100), (512, 94), (512, 225), (0, 204)], SEA)
    for i, colour in enumerate((INK, CORAL, WHITE, INK, WHITE)):
        x = i*47-13
        d.rectangle((x, 141, x+43, 175), colour)
        d.polygon([(x-2, 141), (x+21, 119), (x+45, 141)], NAVY)
        for j in (6, 25):
            d.rectangle((x+j, 148, x+j+9, 161), GOLD)
    d.rectangle((0, 173, 512, 288), NAVY)
    for y in range(180, 288, 10):
        for x in range((y*29) % 97-40, 510, 97):
            d.line((x, y, x+47, y), TEAL if x < 272 or x > 408 else ASH, width=3)
    d.polygon([(204, 206), (373, 206), (341, 230), (221, 230)], CLAY)
    d.polygon([(216, 199), (293, 37), (293, 199)], LINEN)
    d.polygon([(301, 65), (354, 199), (301, 199)], WHITE)
    d.polygon([(294, 37), (294, 53), (249, 45)], CORAL)
    for x, y in ((99, 69), (146, 46), (196, 74)):
        d.line([(x-15, y-5), (x, y+1), (x+11, y-9)], INK, width=3)
    return image


def print_frame(m):
    m.framed(WALNUT, (0, -.031, .584), (1.932, .062, 1.168), harbour, (1.81, 1.018), .012)
    if m.near:
        m.box(BRASS, (0, -.044, .079), (.412, .046, .022))
        if m.fine:
            for x in (-.932, .932):
                for z in (.035, 1.133):
                    m.disc(BRASS, (x, -.065, z), .008, .008, "+y", 8)
