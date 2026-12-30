"""Small opaque albedo prints for the joinery, inlaid stone and area rugs."""

from functools import cache
from math import cos, sin, tau
from random import Random

from PIL import Image, ImageDraw

from branding import mark
from cloth import shade
from houses import ATELIER, COAST, CREAM, SILK, VINTAGE


@cache
def surface(shop):
    """Punch sheet metal, vein the stone or cut the boards along their grain."""
    base = shop.panel if shop is VINTAGE else shop.counter
    image = Image.new("RGB", (320, 128), base)
    d = ImageDraw.Draw(image)
    rng = Random(24)
    if shop is VINTAGE:
        for i in range(16):
            for j in range(40):
                x, y = j*8+3+i % 2, i*8+3
                d.ellipse((x-1, y-1, x+1, y+2), CREAM)
                d.ellipse((x-1, y-1, x+1, y+1), shop.metal)
    elif shop is SILK:
        for _ in range(92):
            start = rng.randrange(-160, 320)
            path = [(start+x*5, x*4+rng.randrange(-2, 3)) for x in range(33)]
            d.line(path, shade(base, rng.uniform(.92, 1.05)))
    else:
        for i in range(164):
            x, y = rng.randrange(-70, 264), rng.randrange(128)
            d.line((x, y, x+38, y+1, x+78, y), fill=shade(base, rng.uniform(.875, 1.116)))
        for y in range(32, 127, 32):
            d.line((0, y, 320, y), shade(base, .78))
            d.line((0, y+1, 320, y+1), shade(base, 1.08))
    return image


@cache
def textile(shop):
    """Use a different repeat and border for each house, leaving the table centre quiet."""
    paper = shop.ink if shop in (COAST, ATELIER) else shop.panel
    image = Image.new("RGB", (448, 288), paper)
    d = ImageDraw.Draw(image)
    if shop is VINTAGE:
        for i in range(12):
            for j in range(18):
                if (i+j) % 2:
                    d.rectangle((j*25, i*24, j*25+24, i*24+23), fill=CREAM)
    elif shop is COAST:
        for i in range(-1, 24):
            for j in (0, 1):
                path = [(x, 13*i+4*j+4*sin(tau*x/87+i*.31)) for x in range(449)]
                d.line(path, fill=("#397a78", "#226462")[j], width=2)
    elif shop is SILK:
        for i in range(16):
            mark(d, shop, 224+185*cos(tau*i/16), 144+112*sin(tau*i/16), 13)
    else:
        for i in range(-240, 560, 24):
            d.line((i, 0, i+240, 288), "#433847", 2)
            d.line((i, 0, i-240, 288), "#433847", 2)
        for x in range(8, 448, 24):
            for y in range(24, 288, 48):
                d.polygon([(x-3, y), (x, y-5), (x+3, y), (x, y+5)], shop.accent)
        for y in range(0, 288, 4):
            d.line((0, y, 448, y), shade(paper, 1.17))
    frame = d.ellipse if shop is SILK else d.rectangle
    for offset, colour, weight in ((2, shop.ink, 7), (10, shop.accent, 4), (18, CREAM, 2)):
        frame((offset, offset, 447-offset, 287-offset), outline=colour, width=weight)
    return image


def rug(m, shop):
    w, d = 3.32, 2.13
    if shop is SILK:
        m.drape(shop.ink, [(0, w/2, d/2), (.006, w/2, d/2)], 48)
    else:
        m.box(shop.ink, (0, 0, .003), (w, d, .006))
    if m.near:
        m.panel(textile(shop), (0, 0, .008), w, d, (-90, 0, 0), circle=shop is SILK)
    if m.fine and shop is not SILK:
        for side in (-1, 1):
            for j in range(24):
                y = (j-11.5)*.084
                if shop is ATELIER:
                    for offset in (-.021, 0, .021):
                        m.panel(shop.accent, (side*1.689, y+offset, .004), .062, .012, (-90, 0, 0))
                else:
                    m.box(shop.accent, (side*1.689, y, .003), (.062, .041, .005))
