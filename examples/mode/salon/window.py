"""Four open window stages. A 28 cm deck raises the shoes above the sill."""

from math import cos, pi, sin

import greenware as gw

from branding import card
from houses import ATELIER, COAST, CREAM, SILK, VINTAGE


def button(m, shop):
    for i, size in enumerate((1.06, .807, .566)):
        x, y = -.849+i*.039, .366-i*.035
        m.rail((shop.metal, shop.accent, shop.counter)[i],
               [(x+size*.5, y, .273), (x+size*.5, y, size+.758),
                (x-size*.5, y, size+.758), (x-size*.5, y, .273)], .025, .09)
    m.box(shop.metal, (.904, .356, .594), (.048, .038, .648))
    m.disc(shop.accent, (.904, .333, 1.33), .485, .079, "+y", 36)
    if m.near:
        m.disc("#ffbb70", (.904, .291, 1.33), .401, .013, "+y", 32)
        for x in (.799, 1.009):
            for z in (1.226, 1.434):
                m.disc(shop.ink, (x, .279, z), .055, .016, "+y", 12)


def peaks(m, shop):
    """Layer cut silhouettes from the same foot without hiding the head and shoulders."""
    m.disc(shop.accent, (.968, .367, 1.51), .449, .048, "+y", 36)
    for i, (colour, ridge) in enumerate((
        ("#4d9390", [(-1.55, .81), (-.99, 1.629), (-.33, .77), (.73, 1.416), (1.55, .709)]),
        (shop.ink, [(-1.55, 1.22), (-1.19, .852), (-.681, 1.23), (.356, .586), (1.291, 1.38), (1.55, 1.097)]),
    )):
        outline = [(-1.55, .274), (1.55, .274)] + ridge[::-1]
        m.put(colour, gw.loft([outline], .044, axis="-y", at=(0, .339-i*.062, 0)))
    if m.near:
        snow = [(-1.18, .292, 1.352), (-.875, .292, 1.462), (-.99, .292, 1.629)]
        m.put(CREAM, gw.mesh(snow, [(0, 1, 2)]))
        for x, z in ((.832, 1.529), (1.061, 1.697)):
            m.rail(shop.ink, [(x-.124, .34, z+.051), (x, .34, z), (x+.109, .34, z+.059)], .012)


def petal(m, shop):
    for i, width in enumerate((1.372, 1.238)):
        n = (28, 16, 8)[m.lod]
        path = [(width*cos(pi*j/n), .363, .942+(1.45-i*.143)*sin(pi*j/n)) for j in range(n+1)]
        m.rail(shop.metal, [(width, .363, .262)] + path + [(-width, .363, .262)], .021)
    if m.near:
        for s in (-1, 1):
            for i, h in enumerate((.649, 1.19, .873)):
                x = (.756+i*.194)*s
                m.oval((shop.panel, shop.accent, "#dac4ae")[i], (x, .251, .28+h*.5),
                       (.127, .05, h*.525), turn=(0, s*(i-1)*21, 0), sides=12)


def gallery(m, shop):
    for s in (-1, 1):
        for i in range(4):
            h = 1.232+i*.295
            x = s*(.722+.194*i)
            m.box(shop.panel, (x, .317, .28+h/2), (.172, .142, h), .009)
            if m.near:
                m.box(shop.metal, (x, .242, .28+h/2), (.021, .016, h))
                m.box(shop.metal, (x, .317, .284+h), (.172, .142, .023))


def podium(m, shop):
    """Recess the deck collider by 2 mm so float32 rounding cannot intersect a separate figure."""
    m.slab(shop.ink, (0, 0, .104), (3.15, .844, .208), .079)
    m.slab(shop.counter, (0, 0, .244), (3.265, .939, .072), .098)
    m.slab(shop.panel, (-1.056, 0, .406), (.72, .465, .252), .034)
    if m.near:
        m.slab(shop.accent, (0, 0, .169), (3.173, .868, .026), .086)
        m.slab(shop.metal, (-1.056, 0, .526), (.725, .472, .022), .035)
    {VINTAGE: button, COAST: peaks, SILK: petal, ATELIER: gallery}[shop](m, shop)
    card(m, shop, shop.window, (1.054, -.126, .28), .495, stem=.188)
    m.solid("buehne", (0, 0, .139), (3.231, .921, .278))
    if shop is COAST:
        m.solid("berge", (0, .331, .756), (3.088, .129, .952))
    else:
        for side in (-1, 1):
            m.solid(f"dekor_{side}", (side*1.013, .323, .971), (.719, .153, 1.382))
