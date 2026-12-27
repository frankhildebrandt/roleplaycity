"""Open-front hardware bins and a board of working-size door fittings."""

from functools import lru_cache

from printshop import (BLUE, DARK, DEEP, GOLD, INK, OAK, PAPER, PETROL, RED, SILVER, STEEL, WHITE,
                       canvas, label, price, wood)
from rack import FOUR, carton, stock

TYPES = (("Dübel", "3,90"), ("Schrauben", "4,95"), ("Muttern · 50 St.", "5,90"), ("Scheiben", "3,49"))


@lru_cache
def bore():
    image, d = canvas(48, 48, SILVER)
    d.ellipse((10, 10, 38, 38), DARK)
    d.arc((10, 10, 38, 38), 0, 168, WHITE, 2)
    return image


def fastener(m, kind):
    """Distinguish wall plugs and screws from hex nuts and flat washers."""
    if kind == 0:
        m.box(RED, (0, .01, 0), (.026, .026, .128))
        m.box(RED, (0, .01, .058), (.04, .035, .012))
    elif kind == 1:
        m.box(SILVER, (0, .011, 0), (.019, .019, .127))
        m.bar(DARK, (0, .019, .047), (0, .019, .069), .022, 6)
    elif kind == 2:
        m.disc(SILVER, (0, .022, 0), .044, .044, 6, top=bore())
    else:
        m.disc(SILVER, (0, .006, 0), .043, .012, 10, top=bore())


def bin_row(m, y, i, side):
    for j in range(6):
        x = (j - 2.5) * .398
        color = (BLUE, RED, PETROL, GOLD)[(i + j // 3 + side) % 4]
        size = f"{4 + 2 * j} mm" if i == 0 else f"M {4 + 2 * j}"
        m.box(color, (x, y + .104, .39), (.375, .208, .551),
              front=label(size, color, INK if color == GOLD else WHITE, (96, 48)))
        if m.lod == 0:
            m.box(color, (x, y + .278, .161), (.376, .178, .093))
            for s in (-1, 1):
                m.box(color, (x + .173 * s, y + .24, .317), (.029, .185, .36))
            m.box(STEEL, (x, y + .213, .432), (.31, .035, .413))
            for k in range(3):
                with m.frame((x + (k - 1) * .093, y + .232, .48), yaw=(j + 7 * k) * 13):
                    fastener(m, i)


def bins(m, side):
    for i, y in enumerate(FOUR):
        if m.lod < 2:
            bin_row(m, y, i, side)
        else:
            m.box((RED, BLUE)[(i + side) % 2], (0, y + .15, .41), (2.38, .30, .52))


def schrauben(m):
    stock(m, "Schrauben   /   Dübel", FOUR, bins, TYPES, pallet=True)


def door_sample(m, x, y, i):
    finish = (SILVER, DARK, GOLD)[i % 3]
    m.box(OAK, (x, y, .125), (.512, .664, .155), front=wood(OAK if i % 2 else PAPER, True))
    if m.lod == 2:
        return
    if m.lod == 1:
        m.box(finish, (x - .097, y + .114, .25), (.066, .066, .112))
        m.box(finish, (x, y + .114, .31), (.232, .054, .061))
        return
    m.bar(finish, (x - .097, y + .114, .2), (x - .097, y + .114, .234), .07, 12)
    m.bar(finish, (x - .097, y + .114, .23), (x - .097, y + .114, .31), .028)
    m.bar(finish, (x - .115, y + .114, .31), (x + .117, y + .114, .31), .027, 10)
    m.bar(finish, (x - .097, y - .084, .2), (x - .097, y - .084, .23), .059, 10)
    m.box(INK, (x - .097, y - .084, .232), (.016, .043, .011))
    m.panel(price("Garnitur", "29,95"), (x + .108, y - .217, .207), .21, .09)


def handles(m, side):
    for j in range(4):
        x = (j - 1.5) * .586
        carton(m, (x, .479, .37), (.531, .458, .53), DEEP, label("BESCHLAG", PETROL, WHITE, (144, 96)))
        for i in range(2):
            door_sample(m, x, 1.179 + i * .797, i + j + side)


def beschlag(m):
    stock(m, "Türgriffe   /   Beschläge", (.25, .824, 1.62), handles,
          (("Montage-Set", "9,99"), ("Garnitur", "29,95"), ("Garnitur", "29,95")), peg=True)
