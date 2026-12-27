"""Paint tins, roller sets and brushes for the decorators' aisle."""

from functools import lru_cache

from printshop import (BIRCH, BLUE, DARK, DEEP, GOLD, INK, MINT, OAK, PAPER, PETROL, PLUM, RED, SILVER,
                       SKY, STEEL, WHITE, canvas, label, price, text)
from rack import FOUR, carton, stock

TINTS = (BLUE, SKY, MINT, GOLD, RED, PLUM)
NAMES = ("Meer", "Himmel", "Salbei", "Sand", "Mohn", "Malve")


@lru_cache
def paint_label(index, finish):
    image, d = canvas(384, 106, TINTS[index])
    d.rectangle((0, 0, 383, 17), PETROL)
    for x, y in ((27, 38), (66, 53), (87, 30), (313, 42), (356, 55)):
        d.rounded_rectangle((x, 6, x + 17, y), 8, PETROL)
    d.rounded_rectangle((131, 12, 253, 92), 12, WHITE)
    text(d, (192, 34), finish, 17, DEEP, 101, 8)
    text(d, (192, 58), NAMES[index], 18, INK, 99)
    text(d, (192, 79), "5 L", 12, DEEP)
    return image


def tin(m, x, y, z, tint, finish="WAND", handle=False):
    m.disc(WHITE, (x, y + .169, z), .169, .338, 12, wrap=paint_label(tint, finish))
    m.disc(SILVER, (x, y + .353, z), .178, .03, 12, top=TINTS[tint])
    if handle and m.lod == 0:
        m.rail(STEEL, [(x + a, y + b, z + c) for a, b, c in
                       ((-.168, .28, 0), (-.145, .145, .125), (0, .108, .184),
                        (.145, .145, .125), (.168, .28, 0))], .006, 5)
        m.bar(DARK, (x - .046, y + .107, z + .185), (x + .046, y + .107, z + .185), .012)


def tins(m, side):
    for i, y in enumerate(FOUR):
        if m.lod == 2:
            m.box(TINTS[(i + side) % 6], (0, y + .177, .4), (2.31, .354, .46))
            continue
        for j in range(6):
            tint = (5 - j if side else j) if i % 2 else ((j // 2 + i + side) % 6)
            tin(m, (j - 2.5) * .399, y, .49, tint, "LACK" if i % 2 else "WAND", i == 2)


def lack(m):
    stock(m, "Wandfarbe   /   Buntlack", FOUR, tins,
          (("Wandfarbe", "24,90"), ("Lack seidenmatt", "19,80")), pallet=True)


def roller(m, x, y, z, color):
    m.bar(color, (x - .16, y, z), (x + .16, y, z), .067, 14)
    if m.lod:
        m.box(STEEL, (x, y - .161, z), (.02, .285, .02))
        m.box(PETROL, (x, y - .348, z), (.058, .21, .049))
        return
    m.rail(STEEL, [(x + .135, y, z), (x + .201, y, z), (x + .201, y - .137, z),
                   (x, y - .22, z), (x, y - .29, z)], .011, 6)
    m.disc(PETROL, (x, y - .348, z), .032, .21, 8)


def brush(m, x, y, z, color):
    m.box(BIRCH, (x, y - .064, z), (.118, .128, .039))
    m.box(SILVER, (x, y - .158, z), (.12, .07, .047))
    m.box(color, (x, y - .244, z), (.046, .114, .032))
    if m.lod == 0:
        m.disc(color, (x, y - .31, z), .025, .058, 8)
        m.panel(label("60", SILVER, INK, (48, 32)), (x, y - .155, z + .025), .065, .04)


def painters(m, side):
    if m.lod == 2:
        m.box(OAK, (0, .505, .39), (2.35, .51, .52))
        m.box(PAPER, (0, 1.03, .4), (2.34, .42, .52))
        return
    for i in range(5):
        x = (i - 2) * .474
        carton(m, (x, .485, .372), (.45, .47, .57), OAK, label("Maler-Set", DEEP, WHITE, (128, 112)))
        for j in range(3 if m.lod == 0 else 1):
            h = .12 if m.lod == 0 else .36
            m.disc(PAPER, (x, .82 + (j + .5) * h, .437), .17, h - .007, 10, top=BIRCH)
        if m.lod == 0:
            m.disc(OAK, (x, 1.18, .437), .074, .008, 10)
        roller(m, x, 2.175, .201, (PAPER, GOLD, SKY)[(i + side) % 3])
        if not m.lod:
            m.bar(DARK, (x, 2.226, .038), (x, 2.226, .236), .012)
        for k in (-1, 1):
            brush(m, x + k * .1, 1.625, .13, (PETROL, RED, GOLD)[(i + side) % 3])
    m.box(DARK, (0, 1.564, .069), (2.49, .043, .08))
    if not m.lod:
        for y, product, amount in ((1.674, "Pinsel", "2,95"), (2.312, "Farbroller", "8,49")):
            m.box(DARK, (0, y, .071), (.25, .099, .068), front=price(product, amount))


def pinsel(m):
    stock(m, "Pinsel   /   Rollen   /   Abkleben", FOUR[:2], painters,
          (("Maler-Set", "14,95"), ("Kreppband", "3,95")), peg=True)
