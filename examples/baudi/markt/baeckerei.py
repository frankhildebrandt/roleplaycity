"""Korn & Kante, an open bakery concession with its own timber and enamel canopy."""

from functools import lru_cache

from brot import CRUST, FLOUR, GOODS, HONEY, bakery_case, crust
from elektro import shade
from printshop import (BIRCH, CEDAR, DARK, DEEP, GOLD, INK, OAK, PAPER, PETROL, SILVER, WALNUT, WHITE,
                       canvas, label, text, wood)
from service import bell, counter


def wheat(d, x, y):
    d.line((x, y - 43, x, y + 51), GOLD, 5)
    d.ellipse((x - 6, y - 54, x + 6, y - 32), GOLD)
    for i in range(4):
        h = y - 15 + i * 16
        for side in (-1, 1):
            d.polygon([(x, h), (x + side * 16, h - 7), (x + side * 23, h - 24), (x + side * 7, h - 17)], GOLD)


@lru_cache
def bakery_sign():
    image, d = canvas(1024, 160, WALNUT)
    text(d, (512, 57), "Korn & Kante", 97, PAPER, 750, 8)
    text(d, (512, 126), "B Ä C K E R E I    ·    K A F F E E", 31, GOLD, 674)
    for x in (93, 931):
        wheat(d, x, 80)
    for y in (5, 151):
        d.line((14, y, 1010, y), OAK, 3)
    return image


DRINKS = (("Espresso", "2,10 €"), ("Kaffee", "2,40 €"), ("Cappuccino", "3,20 €"), ("Kakao", "2,90 €"))


@lru_cache
def menu(title="Kaffeepause", drinks=DRINKS):
    image, d = canvas(512, 320, INK)
    text(d, (256, 39), title, 48, GOLD, 366, 1)
    d.line((31, 82, 481, 82), GOLD, 3)
    for i, (name, amount) in enumerate(drinks):
        y = 116 + 53 * i
        text(d, (153, y), name, 34, PAPER, 270)
        text(d, (401, y), amount, 35, WHITE, 162)
    return image


def backdach(m):
    """Keep the back open to the staff aisle and both ends clear of the counter."""
    for x in (-3.063, 3.063):
        m.box(OAK, (x, 1.409, 0), (.161, 2.818, .274), front=wood(OAK, True), sides=wood(OAK, True))
        m.box(DEEP, (x, .184, 0), (.208, .368, .31))
        m.solid("pfosten" + str(x), (x, 1.409, 0), (.208, 2.818, .31))
    m.box(WALNUT, (0, 2.821, 0), (6.456, .222, 1.648))
    m.box(WALNUT, (0, 3.423, .802), (6.45, .995, .224), front=bakery_sign(), back=bakery_sign())
    m.solid("dach", (0, 3.335, .053), (6.456, 1.25, 1.754))
    side = label("Bäckerei", DEEP, PAPER, (384, 128))
    for x in (-3.17, 3.17):
        m.box(WALNUT, (x, 3.297, -.055), (.141, .735, 1.486), sides=side)
    if m.lod == 2:
        return
    m.box(GOLD, (0, 3.952, .806), (6.503, .064, .268))
    for i in range(25):
        x = (i - 12) * .258
        color = PAPER if i % 2 else PETROL
        with m.frame((x, 2.777, .934), pitch=19):
            m.box(color, (0, 0, 0), (.257, .066, .533))
        m.box(color, (x, 2.629, 1.173), (.257, .152, .057))
    for x in (-1.953, 0, 1.953):
        m.disc(DARK, (x, 2.631, .326), .019, .19)
        shade(m, (x, 2.266, .326), PETROL)
    if not m.lod:
        for i in range(9):
            m.box(BIRCH, (0, 2.702, -.74 + i * .171), (6.311, .033, .117), top=wood())
        for x in (-3.063, 3.063):
            for y in (.378, 2.524):
                m.box(GOLD, (x, y, 0), (.184, .067, .293))


def brottheke(m, title="Korn & Kante", goods=GOODS, currency="{} €"):
    m.solid("theke", (0, .674, 0), (3.77, 1.348, 1.016))
    m.box(DEEP, (0, .076, 0), (3.614, .152, .838))
    m.box(CEDAR, (0, .411, 0), (3.728, .57, .944), front=wood(OAK))
    m.box(OAK, (0, .724, 0), (3.778, .078, 1.01), top=wood())
    m.box(BIRCH, (0, .782, .216), (3.693, .048, .44))
    m.box(CEDAR, (0, .904, -.202), (3.685, .264, .411), front=wood(OAK))
    bakery_case(m, goods, currency)
    for x in (-1.845, 1.845):
        for z in (-.431, .463):
            m.box(WALNUT, (x, 1.06, z), (.045, .609, .046))
        m.box(SILVER, (x, 1.371, 0), (.055, .052, .966))
    m.box(OAK, (0, 1.388, -.346), (3.743, .061, .336), top=wood())
    m.box(SILVER, (0, 1.368, .464), (3.754, .058, .047))
    if m.lod < 2:
        m.box(PAPER, (0, 1.333, .445), (3.629, .017, .032))
        m.box(GOLD, (0, .677, .486), (3.735, .021, .051))
        for x in (-.598, .598):
            m.box(SILVER, (x, 1.065, .463), (.019, .584, .022))
        for i in range(37):
            x = (i - 18) * .10
            m.box(BIRCH, (x, .413, .482), (.081, .499, .041), front=wood(BIRCH, True))
        m.box(WALNUT, (0, .405, .512), (1.778, .308, .041),
              front=label(title, WALNUT, PAPER, (384, 80)))


def backkasse(m):
    counter(m, 1.848, DEEP)
    m.panel(bakery_sign(), (0, .506, .468), 1.556, .243)
    if m.lod < 2:
        bell(m, -.491, 1.02, .309)
        for i in range(3):
            m.box(PAPER, (.594, 1.029 + .02 * i, -.24), (.348, .017, .413))
    if not m.lod:
        m.box(BIRCH, (.589, 1.084, -.24), (.363, .018, .414), top=wood(BIRCH))


def kaffeebar(m, board=menu):
    counter(m, 1.848, OAK)
    m.solid("tafel", (0, 1.862, -.437), (1.827, 1.684, .123))
    m.box(WALNUT, (0, 1.862, -.437), (1.827, 1.684, .123))
    m.panel(board(), (0, 2.229, -.369), 1.682, .883)
    if m.lod < 2:
        m.box(GOLD, (0, 2.724, -.432), (1.87, .044, .154))
        if not m.lod:
            for x in (-.858, .858):
                m.bar(GOLD, (x, 1.794, -.362), (x, 2.671, -.362), .012, 12)
            m.panel(wood(OAK), (0, .524, .462), 1.56, .617)
        for i in range(2):
            x = .65 + i * .121
            m.profile(PAPER, (x, 1.02, -.076), ((0, .038), (.267, .055)), 20 if not m.lod else 10, top=WALNUT)
            if not m.lod:
                for j in range(6):
                    m.disc(WHITE, (x, 1.164 + j * .024, -.076), .058, .009, 20)


@lru_cache
def wicker():
    """Stagger split willow over the vertical stakes."""
    image, draw = canvas(384, 160, WALNUT)
    for x in range(0, 384, 12):
        draw.rectangle((x, 0, x+3, 159), BIRCH)
    for y in range(0, 160, 8):
        for x in range(-24 + (y//8 % 2)*12, 384, 24):
            draw.rounded_rectangle((x+3, y, x+24, y+6), 2, OAK)
            draw.line((x+6, y+1, x+21, y+1), BIRCH)
    return image


def baguettekorb(m, tag="Baguette   2,45 €"):
    """Slanted sticks rest inside a hooped, tapered bakery basket."""
    m.solid("korb", (0, .493, 0), (.633, .986, .633))
    sides = 36 if not m.lod else 18
    m.profile(OAK, (0, 0, 0), ((0, .265), (.73, .326), (.779, .327)), sides, top=WALNUT, wrap=wicker())
    for y, r in ((.079, .283), (.661, .33), (.751, .341)):
        m.disc(WALNUT if y < .7 else BIRCH, (0, y, 0), r, .047, sides)
    for i in range(7):
        x, z = (i % 3 - 1) * .154, (i // 3 - 1) * .157
        h = .46 + .057 * (i % 3)
        with m.frame((x, .754, z), roll=-x * 56, pitch=z * 57):
            tint = HONEY if i % 2 else CRUST
            rings = ((0, .059), (h-.074, .063), (h-.025, .053), (h, .022)) if not m.lod else ((0, .059), (h, .052))
            m.profile(tint, (0, 0, 0), rings, 16 if not m.lod else 10, wrap=crust(tint))
            if not m.lod:
                for j in range(3):
                    with m.frame((0, h - .127 - j * .112, .062), roll=31):
                        m.box(FLOUR, (0, 0, 0), (.072, .011, .005))
    if m.lod < 2:
        m.box(DEEP, (0, .49, .316), (.376, .178, .042), front=label(tag, DEEP, WHITE))
