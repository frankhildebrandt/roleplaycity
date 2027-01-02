"""Original shop marks and prices. Fonts are rasterised only during the build."""

from functools import cache
from math import cos, sin, tau

from PIL import Image, ImageDraw, ImageFont

from houses import ATELIER, COAST, CREAM, SILK, VINTAGE


@cache
def font(serif, size):
    mac, win, linux = ("Georgia Bold", "georgiab", "DejaVuSerif-Bold") if serif else (
        "Arial Bold", "arialbd", "DejaVuSans-Bold")
    for path in (f"/System/Library/Fonts/Supplemental/{mac}.ttf", f"C:/Windows/Fonts/{win}.ttf",
                 f"/usr/share/fonts/truetype/dejavu/{linux}.ttf"):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(draw, at, words, size, colour, width, serif=False):
    """Fit the ink into the available card stock, including accents and the euro symbol."""
    face = font(serif, size)
    if face.getlength(words) > width:
        face = font(serif, int(size * width / face.getlength(words)))
    a, b, c, d = face.getbbox(words)
    draw.text((round(at[0]-(a+c)/2), round(at[1]-(b+d)/2)), words, font=face, fill=colour)


def mark(draw, shop, x, y, r):
    """A four-hole button, a breaking wave, a blossom and a monogram."""
    colour, width = shop.accent, max(1, round(r*.11))
    if shop is VINTAGE:
        draw.ellipse((x-r, y-r, x+r, y+r), colour)
        for u, v in ((-1, -1), (-1, 1), (1, -1), (1, 1)):
            a, b, d = x+u*r*.31, y+v*r*.31, r*.14
            draw.ellipse((a-d, b-d, a+d, b+d), CREAM)
    elif shop is COAST:
        draw.ellipse((x-r*.41, y-r, x+r*.41, y-r*.18), colour)
        for line in range(3):
            draw.line([(x+r*(i/16-1), y+r*(.03+.29*line+.13*sin(i*tau/32))) for i in range(33)],
                      fill=colour if line == 0 else CREAM, width=width)
    elif shop is SILK:
        for i in range(6):
            a = tau*i/6
            b, c, d = x+r*.57*sin(a), y+r*.57*cos(a), r*.41
            draw.ellipse((b-d, c-d, b+d, c+d), colour, CREAM, max(1, width//2))
        draw.ellipse((x-r*.26, y-r*.26, x+r*.26, y+r*.26), shop.metal)
    else:
        draw.line([(x-r, y), (x, y-r), (x+r, y), (x, y+r), (x-r, y)], fill=colour, width=width)
        text(draw, (x, y), "H", int(r*1.12), colour, r*1.15, True)


@cache
def brand(shop, cashier=False):
    image = Image.new("RGB", (480, 144), shop.ink)
    draw = ImageDraw.Draw(image)
    mark(draw, shop, 65, 72, 43)
    formal = shop in (SILK, ATELIER)
    if cashier:
        text(draw, (284, 54), "K A S S E", 65, CREAM, 315, formal)
        text(draw, (284, 109), shop.name, 28, CREAM, 295, formal)
    else:
        text(draw, (285, 73), shop.name, 56, CREAM, 326, formal)
    return image


@cache
def price(shop, offer):
    """Print a starting price in euros. A second line of text replaces the price."""
    label, terms = offer
    if isinstance(terms, int):
        terms = f"ab {terms:,} €".replace(",", ".")
    dark = shop in (COAST, ATELIER)
    paper, ink = (shop.ink, CREAM) if dark else (CREAM, shop.ink)
    image = Image.new("RGB", (320, 176), paper)
    draw = ImageDraw.Draw(image)
    formal = shop in (SILK, ATELIER)
    text(draw, (160, 42), label, 39, ink, 287, formal)
    draw.line((55, 75, 265, 75), fill=shop.accent, width=4)
    text(draw, (160, 122), terms, 60, ink, 285, formal)
    return image


def card(m, shop, offer, at, width=.385, *, stem=0, both=False):
    """Place a small two-colour enamel holder. The foot marks the support surface."""
    x, y, z = at
    h = width * .55
    if stem and m.near:
        m.box(shop.metal, (x, y, z+.006), (width*.52, .108, .012))
        m.box(shop.metal, (x, y, z+stem*.5), (.019, .019, stem))
    m.box(shop.metal, (x, y, z+stem+h/2), (width+.016, .024, h+.016), .004)
    if m.near:
        for side in (-1, 1) if both else (-1,):
            m.panel(price(shop, offer), (x, y+side*.014, z+stem+h/2), width, h,
                    turn=(0, 0, 180 if side > 0 else 0))
