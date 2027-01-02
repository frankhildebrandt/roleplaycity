"""Display islands for folded sweatshirts, boots, silk scarves and bespoke waistcoats."""

from functools import cache

from PIL import Image, ImageDraw

from branding import card, mark
from houses import ATELIER, COAL, COAST, CREAM, SILK, VINTAGE
from shoes import shoe
from stock import carton, stack
from surfaces import surface
from tailor import bench


@cache
def silk(colour):
    image = Image.new("RGB", (96, 224), colour)
    d = ImageDraw.Draw(image)
    for row in range(6):
        for x in (23, 72):
            mark(d, SILK, x, 23+row*36, 12)
    d.rectangle((4, 4, 91, 219), outline=CREAM, width=3)
    return image


def scarves(m, shop):
    for x in (-.894, .894):
        m.disc(shop.metal, (x, .131, .364), .018, .728, sides=10)
        m.disc(shop.metal, (x, .131, .019), .123, .038, sides=14)
    m.disc(shop.metal, (0, .131, .724), .022, 1.94, "+x", 12)
    for i, colour in enumerate(shop.cloth[:5]):
        x, h = (i-2)*.325, .594-(i % 3)*.045
        m.box(colour, (x, .131, .751-h/2), (.266, .064, h), .009)
        if m.near:
            for s in (-1, 1):
                m.panel(silk(colour), (x, .131+s*.034, .751-h/2), .254, h-.007,
                        turn=(0, 0, 180 if s > 0 else 0))
        if m.fine:
            for j in range(8):
                m.box(colour, (x+(j-3.5)*.032, .112, .729-h), (.012, .013, .054))
    for x in (-.621, .621):
        with m.frame((x, -.257, 0)):
            stack(m, shop.cloth, 3, .04)


def footwear(m, shop):
    for i, colour in enumerate(("#a5633a", "#374450", "#7c493a")):
        x = (i-1)*.719
        m.box(shop.panel, (x, .096, .112), (.595, .509, .224), .024)
        if m.fine:
            m.box(shop.accent, (x, -.162, .162), (.53, .011, .018))
        for s in (-1, 1):
            with m.frame((x+s*.131, .128, .224), s*17):
                shoe(m, "boot", colour, shop.accent)
        if i != 1:
            with m.frame((x, -.289, 0), 63 if i == 0 else -63):
                shoe(m, "boot", colour, COAL)


def knits(m, shop):
    for i in range(4):
        with m.frame(((i-1.5)*.528, .224, 0)):
            stack(m, shop.cloth[i:] + shop.cloth[:i], 4+i % 3)
    for i in (0, 1, 4):
        with m.frame(((i-2)*.414, -.228, 0), 5-i*3):
            stack(m, shop.cloth[2-i:], 3)


def table(m, shop, offer=None):
    """Stock the lower deck before adding the independent displays on the 81 cm top."""
    if shop is SILK:
        m.slab(shop.panel, (0, 0, .395), (1.411, .66, .79), .302)
        m.slab(shop.metal, (0, 0, .053), (1.573, .741, .106), .311)
    else:
        for x in (-.982, .982):
            m.box(shop.panel, (x, 0, .383), (.138, .867, .766), .016)
        m.box(shop.counter, (0, 0, .15), (1.902, .857, .066))
        if m.near:
            for i in range(4):
                with m.frame(((i-1.5)*.43, -.133, .183)):
                    carton(m, shop.cloth[i])
    m.slab(shop.counter, (0, 0, .769), (2.31, 1.067, .082), .302 if shop is SILK else .056)
    if m.fine:
        m.panel(surface(shop), (0, 0, .812), 2.162, .825, (-90, 0, 0))
        m.box(shop.metal, (0, -.531, .757), (1.69, .018, .018))
    with m.frame((0, 0, .813)):
        {VINTAGE: knits, COAST: footwear, SILK: scarves, ATELIER: bench}[shop](m, shop)
        foot = (.197 if shop is VINTAGE else 0, -.439, 0)
        if shop is ATELIER:
            foot = (0, -.35, .018)
        card(m, shop, offer or shop.table, foot, .354, stem=.063)
    m.solid("tisch", (0, 0, .405), (2.25, 1.031, .81))
