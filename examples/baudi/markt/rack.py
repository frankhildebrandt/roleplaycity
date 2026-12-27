"""A 2.68 × 1.46 m gondola. One model holds the stock and steelwork on both sides."""

from printshop import (BIRCH, CEDAR, DARK, DEEP, GOLD, ICE, OAK, PAPER, PETROL, STEEL, WHITE, brand,
                       label, pegboard, price, wood)

FOUR = (.25, .82, 1.39, 1.96)
THREE = (.25, 1.0, 1.75)


def carton(m, at, size, color, print_face=None):
    """Folded boxes have a tape seam and a stock label."""
    x, y, z = at
    w, h, d = size
    m.box(color, at, size, front=print_face)
    if m.lod == 0:
        m.box(PAPER, (x, y + h / 2 + .001, z), (.10 * w, .002, d))
        if print_face is None:
            m.panel(brand(), (x - .21 * w, y + .14 * h, z + d / 2 + .002), .36 * w, .18 * h)


def reserve(m):
    """Leave a small gap under the top pallet for the forklift tines."""
    m.box(OAK, (0, 2.781, 0), (2.43, .055, 1.26), front=wood())
    if m.lod < 2:
        for x in (-1.13, -.39, .39, 1.13):
            m.box(CEDAR, (x, 2.697, 0), (.13, .113, 1.22))
        for i in range(4):
            x = (i - 1.5) * .598
            h = (.477, .477, .55, .55)[i]
            carton(m, (x, 2.809 + h / 2, 0), (.58, h, 1.13), BIRCH if i < 2 else OAK)
            if m.lod == 0:
                m.box(PETROL, (x + .124, 2.81 + h / 2, 0), (.034, h + .006, 1.14))
    else:
        m.box(OAK, (0, 3.01, 0), (2.35, .656, 1.12))


def frame(m, title, tiers, peg=False, pallet=False):
    """The uprights terminate under the gold rail and the sign sits on top of it."""
    m.solid("rack", (0, 1.32, 0), (2.68, 2.64, 1.46))
    m.box(DEEP, (0, .096, 0), (2.62, .192, 1.38))
    panel = pegboard() if peg and m.lod == 0 else (ICE if peg else DARK)
    rail = .029 if m.lod < 2 else 0
    height = 2.4 - rail
    m.box(DARK, (0, (height + .192) / 2, 0), (2.58, height - .192, .08), front=panel, back=panel)
    fascia = label(title, PETROL, WHITE, (512, 64))
    m.box(PETROL, (0, 2.52, 0), (2.68, .24, 1.46), front=fascia, back=fascia)
    for x in (-1.29, 1.29):
        for z in (-.666, .666):
            m.box(DEEP, (x, height / 2, z), (.10, height, .106))
            if m.lod < 2:
                m.box(GOLD, (x, .282, z), (.131, .564, .129))
        if m.lod == 0:
            with m.frame((x, 1.28, 0), pitch=60 if x > 0 else -60):
                m.box(STEEL, (0, 0, 0), (.04, 1.44, .047))
    for y in tiers:
        m.box(STEEL, (0, y - .035, 0), (2.56, .07, 1.43), top=ICE, front=GOLD, back=GOLD)
    if rail:
        m.box(GOLD, (0, height + rail / 2, 0), (2.68, rail, 1.476))
    if pallet:
        reserve(m)
        m.solid("reserve", (0, 3, 0), (2.43, .72, 1.24))


def tickets(m, tiers, items):
    if m.lod == 2:
        return
    for i, y in enumerate(tiers):
        name, amount = items[i % len(items)]
        for x in (-.875, 0, .875):
            m.panel(price(name, amount, x == 0), (x, y - .035, .718), .157, .067)


def stock(m, title, tiers, goods, items, *, peg=False, pallet=False):
    """Keep the back readable, even when the bay is used as a freestanding display."""
    frame(m, title, tiers, peg, pallet)
    for side in range(2):
        with m.frame(yaw=side * 180):
            tickets(m, tiers, items)
            goods(m, side)
