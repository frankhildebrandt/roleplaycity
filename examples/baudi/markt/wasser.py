"""Drainage pipes, cutaway couplers and a tiled vanity showroom."""

from functools import lru_cache

from holz import tile
from printshop import (BIRCH, BLUE, DARK, DEEP, GOLD, ICE, INK, OAK, PAPER, PETROL, SILVER, SKY, STEEL,
                       WHITE, canvas, label, price, wood)
from rack import stock


def pipe(m, x, y, z, radius, length, color):
    m.disc(color, (x, y + length / 2, z), radius, length, 12, top=DARK)
    if m.lod < 2:
        m.disc(color, (x, y + length - .061, z), radius + .018, .157, 12, top=INK)
        m.disc(STEEL, (x, y + length - .084, z), radius + .021, .023, 12)


def plumbing(m, side):
    for i in range(8):
        x = (i - 3.5) * .294
        r = (.122, .109, .085, .068)[i // 2]
        length = (1.138, 1.316, 1.47, 1.61)[(i // 2 + side) % 4]
        pipe(m, x, .25, .312, r, length, SILVER if side else STEEL)
        if m.lod == 0:
            pipe(m, x, .25, .594, r * .693, length * .541, SILVER)
        with m.frame((x, 2.117, .421), pitch=90):
            pipe(m, 0, -.178, 0, .105, .351, BLUE if side else SILVER)
    for y in (.525, 1.287):
        m.box(GOLD, (0, y, .667), (2.492, .076, .071))


def rohre(m):
    stock(m, "Rohre   /   Installation", (.25, 1.978), plumbing,
          (("Rohr", "7,95"), ("Muffe", "2,95")))


@lru_cache
def mirror():
    image, d = canvas(192, 192, "#b0d7dc")
    for x, w in ((-115, 13), (-95, 29), (63, 24), (93, 9)):
        d.polygon(((x, 0), (x + w, 0), (x + 178 + w, 192), (x + 178, 192)), "#d6ebed")
    d.ellipse((4, 4, 188, 188), outline=WHITE, width=3)
    return image


@lru_cache
def basin():
    """A sloping porcelain bowl catches more light along its lower inside edge."""
    image, d = canvas(160, 160, WHITE)
    for i in range(54):
        d.ellipse((8 + i, 8 + i, 152 - i, 152 - i), (186 + i, 200 + i, 201 + i))
    d.arc((10, 10, 150, 150), 10, 169, WHITE, 5)
    return image


def tap(m, x, z, color):
    if m.lod:
        m.box(color, (x, .942, z), (.084, .27, .094))
        m.box(color, (x, 1.043, z + .099), (.064, .052, .218))
        return
    m.disc(color, (x, .928, z), .041, .254, 10)
    m.disc(color, (x, 1.059, z), .049, .053, 10)
    m.box(color, (x, 1.028, z + .099), (.064, .043, .218))
    m.box(color, (x, 1.102, z + .037), (.061, .032, .147))
    m.disc(DARK, (x, 1.001, z + .183), .024, .023, 8)
    m.disc(SILVER, (x, .818, z), .064, .035, 10)


def vanity(m, x, side):
    with m.frame((x, 0, 0)):
        m.box(DEEP, (0, .42, .338), (1.119, .698, .53), front=wood(BIRCH if side == 0 else OAK))
        m.box(WHITE, (0, .785, .367), (1.166, .068, .641))
        m.box(SILVER, (0, .681, .642), (.346, .027, .083))
        m.profile(WHITE, (0, .816, .461), ((0, .136), (.067, .186), (.139, .19)),
                  20, top=basin(), stretch=(1.74, 1))
        if not m.lod:
            m.disc(SILVER, (0, .959, .461), .029, .009, 10)
        if m.lod < 2:
            tap(m, 0, .164, DARK if side else STEEL)
        with m.frame((0, 1.725, .116), pitch=90):
            m.disc(DEEP, (0, 0, 0), .453, .093, 24, top=SKY)
            if m.lod < 2:
                m.disc(ICE, (0, .049, 0), .419, .01, 24, top=mirror())
        if m.lod == 0:
            m.panel(price("Waschtisch", "249,00"), (.356, .528, .61), .296, .128)
            m.box(DARK, (0, .438, .601), (1.097, .019, .025))
            m.box(SILVER, (0, .369, .642), (.346, .027, .083))
            m.box(PAPER, (0, 2.267, .157), (.776, .056, .223))


def bad(m):
    m.solid("stand", (0, .406, 0), (2.68, .812, 1.428))
    m.solid("display", (0, 1.725, 0), (2.68, 1.826, .192))
    m.box(DEEP, (0, .043, 0), (2.68, .086, 1.424))
    m.box(SILVER, (0, 1.243, 0), (2.524, 2.314, .16), front=tile(2), back=tile(1))
    fascia = label("Badmöbel   /   Armaturen", PETROL, WHITE, (512, 64))
    m.box(PETROL, (0, 2.52, 0), (2.68, .24, .67), front=fascia, back=fascia)
    for s in (-1, 1):
        m.box(DEEP, (s * 1.301, 1.243, 0), (.078, 2.314, .214))
    for side in range(2):
        with m.frame(yaw=180 * side):
            for x in (-.62, .62):
                vanity(m, x, side)
