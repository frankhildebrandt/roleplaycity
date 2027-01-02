"""Fresh bread and pastries built directly into the two display units."""

from functools import lru_cache
from math import cos, sin
from random import Random

from printshop import BIRCH, CEDAR, DARK, GOLD, OAK, PAPER, WALNUT, canvas, label, price, wood

CRUST, HONEY, RYE, FLOUR = "#c46a27", "#e79a3d", "#8d4521", "#ffe4a6"


@lru_cache
def crust(tint, scored=False):
    image, d = canvas(144, 96, tint)
    rng = Random(53)
    if not scored:
        for i in range(18):
            color = tuple(int(tint[n:n + 2], 16) - 2 * i for n in (1, 3, 5))
            d.line((0, 78 + i, 143, 78 + i), color)
    for _ in range(159):
        x, y = rng.randrange(144), rng.randrange(96)
        c = rng.choice((OAK, CEDAR, tint, tint, BIRCH))
        d.line((x, y, x + rng.randrange(1, 4), y - 1), c, 2)
    if scored:
        for x in (29, 72, 115):
            d.polygon([(x - 9, 77), (x - 7, 37), (x + 12, 14), (x + 7, 54)], FLOUR)
    return image


def loaf(m, at, rye=False, small=False):
    """Three scored cuts distinguish the oval sourdough loaves from bread rolls."""
    w, h, d = (.098, .08, .073) if small else (.199, .149, .115)
    tint = HONEY if small else (RYE if rye else CRUST)
    rings = [(0, .74), (.41 * h, 1), (.81 * h, .871), (h, .646)]
    if m.lod:
        rings = [rings[0], (.65 * h, 1), rings[-1]]
    m.profile(tint, at, rings, sides=16 if not m.lod else 12, stretch=(w, d), top=crust(tint, not small), wrap=crust(tint))


def pretzel(m, at):
    if m.lod:
        loaf(m, at, small=True)
        return
    with m.frame(at):
        path = ((-.088, .061), (.041, -.057), (.074, -.077), (.115, -.067), (.132, -.017),
                (.102, .042), (.055, .074), (0, .084), (-.055, .074), (-.102, .042),
                (-.132, -.017), (-.115, -.067), (-.074, -.077), (-.041, -.057), (.088, .061))
        m.rail(RYE, [(x, .021, z) for x, z in path], .021, 6)
        for x, z in path[::2]:
            m.box(PAPER, (x, .042, z), (.009, .004, .008))


@lru_cache
def cinnamon():
    image, d = canvas(112, 112, BIRCH)
    path = [(56 + i * .51 * cos(.21 * i), 56 + i * .51 * sin(.21 * i)) for i in range(105)]
    d.line(path, RYE, 8)
    d.line(path, CRUST, 3)
    return image


def spiral(m, at):
    m.profile(HONEY, at, ((0, .063), (.053, .091), (.081, .079)), 18 if not m.lod else 12, top=cinnamon())


def cherry(m, at):
    with m.frame(at):
        m.profile(HONEY, (0, 0, 0), ((0, .083), (.023, .11), (.068, .102)), 18 if not m.lod else 12, top=PAPER)
        for x, z in ((-.043, .019), (.043, .012), (0, -.031)):
            m.profile("#a3203c", (x, .068, z), ((0, .035), (.028, .03), (.041, .017)), 8)


GOODS = (("Brötchen", "0,65"), ("Brezel", "1,70"), ("Zimtschnecke", "1,95"),
         ("Roggenlaib", "3,95"), ("Landbrot", "3,45"), ("Kirschtörtchen", "2,95"))


def bakery_case(m, goods=GOODS, currency="{} €"):
    """Two stepped trays keep the far row of baked goods and its prices in view."""
    for x in (-1.19, 0, 1.19):
        for y, z in ((.833, .211), (1.078, -.183)):
            m.box(WALNUT, (x, y - .021, z), (1.135, .042, .368), top=wood(BIRCH))
    if m.lod == 2:
        for i in (-1, 0, 1):
            m.box(HONEY if i else CRUST, (i * 1.19, .893, .212), (1.055, .12, .284))
            m.box(RYE, (i * 1.19, 1.138, -.181), (1.037, .12, .277))
        return
    for j in (-1, 1):
        loaf(m, (-1.19 + .259 * j, 1.078, -.182), rye=True)
        loaf(m, (.259 * j, 1.078, -.182))
    for i in range(3):
        cherry(m, (1.19 + (i - 1) * .321, 1.078, -.194))
        pretzel(m, ((i - 1) * .341, .833, .218))
        for s in (-1, 1):
            loaf(m, (-1.19 + (i - 1) * .301, .833, .209 + s * .081), small=True)
            spiral(m, (1.19 + (i - 1) * .299, .833, .218 + s * .088))
    for j, (name, amount) in enumerate(goods):
        y, z = (.827, .432) if j < 3 else (1.071, .039)
        m.box(DARK, ((j % 3 - 1) * 1.19, y, z), (.302, .132, .02), front=price(name, amount, currency=currency))


def brotregal(m, title="F R I S C H   G E B A C K E N"):
    m.solid("regal", (0, 1.26, 0), (3.77, 2.52, .747))
    m.box(WALNUT, (0, 1.497, -.337), (3.596, 1.558, .078), front=wood(WALNUT, True))
    m.box(OAK, (0, .359, 0), (3.596, .718, .717), front=wood(OAK))
    for x in (-1.842, 1.842):
        m.box(BIRCH, (x, 1.255, 0), (.088, 2.51, .741), sides=wood(BIRCH, True))
    for i, y in enumerate((.835, 1.364, 1.893)):
        m.box(OAK, (0, y - .057, 0), (3.672, .114, .739), front=wood(OAK), top=wood())
        if m.lod == 2:
            m.box(CRUST if i % 2 else HONEY, (0, y + .083, .055), (3.434, .166, .422))
            continue
        for j in range(7):
            x = (j - 3) * .497
            with m.frame((x, y, .125), yaw=7 * ((j + i) % 3 - 1)):
                loaf(m, (0, 0, 0), rye=(i + j) % 3 == 0)
            if m.lod == 0 and j % 3 == 0:
                loaf(m, (x, y, -.134))
        m.box(GOLD, (0, y + .045, .308), (3.62, .026, .022))
        for x in (-1.742, 0, 1.742):
            m.box(GOLD, (x, y + .022, .308), (.023, .069, .025))
        m.box(PAPER, (0, y - .124, .254), (3.612, .032, .059))
    header = label(title, WALNUT, PAPER, (512, 64))
    m.box(WALNUT, (0, 2.396, 0), (3.783, .246, .764), front=header)
    if not m.lod:
        for x in (-1.185, 0, 1.185):
            m.box(CEDAR, (x, .42, .355), (1.117, .522, .043), front=wood(BIRCH))
            m.bar(WALNUT, (x-.12, .568, .392), (x+.12, .568, .392), .019, 12)
