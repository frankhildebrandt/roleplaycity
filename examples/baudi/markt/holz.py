"""Natural timber packs, edge-on boards, textile rolls and sample tiles."""

from functools import lru_cache

from printshop import (AMBER, BIRCH, BLUE, CEDAR, DARK, DEEP, GOLD, ICE, INK, MINT, OAK, PAPER, PETROL,
                       RED, SILVER, SKY, STEEL, WALNUT, WHITE, band, canvas, label, wood)
from rack import FOUR, THREE, stock

GRAINS = (BIRCH, OAK, CEDAR, WALNUT)
TEXTILES = (PETROL, SILVER, AMBER, SKY, RED, DEEP, PAPER, OAK)


def timber(m, side):
    for i, y in enumerate(FOUR):
        tone = GRAINS[(i + side) % 4]
        n = (i + 2, 2, 1)[m.lod]
        h = .388 / n
        for j in range(n):
            m.box(tone, (0, y + h * (j + .5), .398), (2.38 - .016 * j, h - .008, .525),
                  front=wood(tone), top=wood(tone))
        if m.lod < 2:
            for x in (-.88, .88):
                m.box(PETROL, (x, y + .196, .4), (.047, .392, .534))
        if not m.lod:
            for x in (-.855, .855):
                m.panel(label("2,40 m", WHITE, INK, (96, 48)),
                        (x, y + .216, .671), .165, .075)


def balken(m):
    stock(m, "Bauholz   /   Leisten", FOUR, timber,
          (("Fichte", "3,95"), ("Kiefer", "6,80"), ("Lärche", "8,90"), ("Nussbaum", "19,95")))


def boards(m, side):
    n = (14, 8, 4)[m.lod]
    for i in range(n):
        w = 2.4 / n
        h = 2.01 - .143 * ((i // 3 + side) % 4)
        tone = GRAINS[(i * 4 // n + side) % 4]
        x = (i - n / 2 + .5) * w
        m.box(tone, (x, .25 + h / 2, .348), (w - .011, h, .534),
              front=wood(tone, True), sides=wood(tone, True))
    for y in (.525, 1.48):
        m.box(GOLD, (0, y, .652), (2.48, .073, .045))
        if m.lod == 0:
            for x in (-.83, 0, .83):
                m.box(DEEP, (x, y, .346), (.026, .089, .615))


def platten(m):
    stock(m, "Leimholz   /   Regalböden", (.25,), boards, (("Regalbrett", "12,90"),))


def rolls(m, side):
    for i in range(6):
        x = (i - 2.5) * .400
        h = 1.95 - .117 * ((i + 2 * side) % 4)
        color = TEXTILES[(i + 3 * side) % len(TEXTILES)]
        m.disc(color, (x, .25 + h / 2, .39), .184, h, 14)
        if m.lod < 2:
            m.disc(WHITE, (x, .88, .39), .192, .165, 14, wrap=band("VINYL" if side else "FILZ", PAPER, DEEP))
            m.disc(OAK, (x, .25 + h, .39), .082, .029, 10, top=DARK)
        if not m.lod:
            m.disc(DARK, (x, .267 + h, .39), .057, .011, 10)
            for y in (.497, 1.52):
                m.disc(PETROL, (x, y, .39), .191, .035, 14)
    m.bar(SILVER, (-1.25, 1.254, .628), (1.25, 1.254, .628), .027)


def rollen(m):
    stock(m, "Meterware   /   Filz & Vinyl", (.25,), rolls, (("Belag / m²", "9,90"),))


@lru_cache
def tile(i):
    base, accent = ((PAPER, BLUE), (PETROL, MINT), (ICE, STEEL), (BIRCH, CEDAR))[i % 4]
    image, d = canvas(128, 128, base)
    for x in range(0, 129, 64):
        for y in range(0, 129, 64):
            d.polygon([(x - 30, y), (x, y - 30), (x + 30, y), (x, y + 30)], accent)
            if i % 2 == 0:
                d.ellipse((x - 19, y - 19, x + 19, y + 19), WHITE)
                d.ellipse((x - 9, y - 9, x + 9, y + 9), accent)
    return image


def samples(m, side):
    for i, y in enumerate(THREE):
        for j in range(4):
            x = (j - 1.5) * .595
            face = wood(GRAINS[j]) if i == 0 else tile((i + side + j) % 4)
            with m.frame((x, y + .322, .429), pitch=-18):
                m.box(SILVER, (0, 0, 0), (.568, .584, .258), front=face)
                if m.lod == 0:
                    m.box(DARK, (0, -.289, .137), (.579, .043, .034))
    if m.lod < 2:
        for y in THREE:
            m.box(STEEL, (0, y + .033, .648), (2.48, .066, .04))


def fliesen(m):
    stock(m, "Fliesen   /   Dekore", THREE, samples,
          (("Holzoptik", "19,95"), ("Mosaik", "14,90"), ("Dekor", "22,95")))
