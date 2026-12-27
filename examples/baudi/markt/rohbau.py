"""Masonry, dry mixes and insulation are sold in heavy packs at floor level."""

from functools import lru_cache

from printshop import (BIRCH, BLUE, CEDAR, DARK, GOLD, ICE, INK, OAK, PAPER, PETROL, RED, SKY, WALNUT,
                       WHITE, band, canvas, striped, text)
from rack import THREE, stock


@lru_cache
def brick():
    image, draw = canvas(112, 80, "#ea986b")
    for x in range(10, 112, 15):
        for y in range(10, 80, 15):
            draw.rounded_rectangle((x - 5, y - 5, x + 5, y + 5), 2, WALNUT)
            draw.line((x - 4, y - 5, x + 4, y - 5), CEDAR, 2)
    return image


@lru_cache
def bag(name, tint):
    image, d = canvas(256, 64, PAPER)
    d.rectangle((0, 0, 19, 63), tint)
    d.rectangle((190, 0, 255, 63), tint)
    text(d, (103, 32), name, 32, INK, 153, 8)
    text(d, (223, 32), "25 kg", 18, WHITE, 58)
    return image


def masonry(m, side):
    for i, y in enumerate(THREE):
        if m.lod == 2:
            m.box(PAPER if i < 2 else CEDAR, (0, y + .24, .386), (2.38, .48, .54))
        elif i < 2:
            mix = 1 if i else 2 * side
            ink = (PETROL, BLUE, RED)[mix]
            name = ("BETON", "MÖRTEL", "PUTZ")[mix]
            for j in range(3):
                for k in range(4 if not m.lod else 2):
                    x = (j - 1) * .791 + .016 * (k % 2)
                    h = .14 if not m.lod else .28
                    m.box(PAPER, (x, y + h * (k + .5), .398), (.754, h - .007, .533), front=bag(name, ink))
                    if not m.lod:
                        m.box(ink, (x + .251, y + h * (k + 1), .392), (.083, .006, .518))
        else:
            for j in range(6):
                layers = (2 + (j + side) % 2) if not m.lod else 1
                for k in range(layers):
                    h = .187 if not m.lod else .54
                    m.box(("#bd5534", "#d56a42")[(j + k) % 2], ((j - 2.5) * .398, y + h * (k + .5), .37),
                          (.382, h - .009, .535), top=brick())
    if not m.lod:
        for x in (-1.18, 1.18):
            m.box(DARK, (x, .38, .69), (.086, .26, .061), front=striped())


def ziegel(m):
    stock(m, "Maurerbedarf   /   Baustoffe", THREE, masonry,
          (("Trockenmix", "7,49"), ("Mörtel", "6,80"), ("Hochlochziegel", "1,29")), pallet=True)


def insulation(m, side):
    for i in range(4):
        x = (i - 1.5) * .592
        m.disc(GOLD if side == 0 else ICE, (x, .87, .39), .288, 1.24, 14, top=BIRCH)
        if m.lod < 2:
            m.disc(WHITE, (x, .864, .39), .292, .53, 14, wrap=band("DÄMMUNG", PETROL, WHITE, 100))
            m.disc(OAK, (x, 1.49, .39), .118, .012, 10, top=WALNUT)
        if not m.lod:
            for y in (.491, 1.263):
                m.disc(PAPER, (x, y, .39), .291, .053, 14)
    n = (5, 2, 1)[m.lod]
    for i in range(n):
        h = .59 / n
        m.box(SKY if side else PAPER, (0, 1.68 + h * (i + .5), .373), (2.38, h - .009, .55))
    if m.lod < 2:
        for x in (-.747, .747):
            m.box(RED, (x, 1.978, .374), (.056, .597, .558))


def daemmung(m):
    stock(m, "Dämmstoffe   /   Innenausbau", (.25, 1.68), insulation,
          (("Dämmrolle", "29,95"), ("Dämmplatte", "4,90")))
