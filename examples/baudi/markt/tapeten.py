"""Four original repeat prints on hanging wallcovering samples."""

from functools import lru_cache

from printshop import (BIRCH, BLUE, CEDAR, DARK, DEEP, GOLD, ICE, MINT, OAK, PAPER, PETROL, PLUM,
                       SILVER, SKY, WHITE, canvas, label)
from rack import carton, stock

PATTERNS = (("Farn", PAPER, PETROL), ("Welle", BLUE, SKY), ("Bogen", BIRCH, CEDAR), ("Raute", PLUM, ICE))


@lru_cache
def swatch(index):
    _, base, ink = PATTERNS[index]
    image, d = canvas(192, 384, base)
    if index == 0:
        for i in range(3):
            x = i * 64 + 31
            d.line((x, 0, x, 383), ink, 2)
            for k in range(16):
                y = k * 28
                s = 1 if (k + i) % 2 else -1
                d.polygon(((x, y), (x + 6*s, y - 25), (x + 27*s, y - 46), (x + 26*s, y - 19)),
                          MINT if k % 3 == 0 else ink)
    elif index == 1:
        for j in range(13):
            for i in range(-1, 4):
                x, y = 64 * i + 32 * (j % 2), 32 * j
                for r in (30, 21, 12):
                    d.arc((x - r, y - r, x + r, y + r), 180, 360, ink, 3)
    elif index == 2:
        for y in (0, 96, 192, 288):
            for x in (48, 144):
                for i in (0, 10, 20, 30):
                    d.arc((x - 43 + i, y + 4 + i, x + 43 - i, y + 90 - i), 180, 360, ink, 4)
                    for s in (1, -1):
                        d.line((x + s*(41-i), y + 47, x + s*(41-i), y + 96), ink, 4)
    else:
        for i in range(3):
            for j in range(6):
                x, y = 64 * i + 32, 64 * j + 32
                d.polygon(((x - 29, y), (x, y - 29), (x + 29, y), (x, y + 29)), outline=ink, width=4)
                d.ellipse((x - 6, y - 6, x + 6, y + 6), GOLD)
    return image


def wallpaper(m, side):
    for i in range(4):
        x, index = (i - 1.5) * .598, (i + 2 * side) % 4
        name, base, _ = PATTERNS[index]
        carton(m, (x, .456, .39), (.54, .412, .488), OAK, label("Kleister", PETROL, WHITE, (136, 88)))
        m.box(base, (x, 1.731, .202), (.56, 1.056, .031), front=swatch(index))
        if m.lod == 2:
            m.box(base, (x, .901, .412), (.542, .242, .231))
            continue
        m.bar(base, (x - .268, .9, .442), (x + .268, .9, .442), .123, 14)
        m.bar(PAPER, (x - .077, .9, .442), (x + .077, .9, .442), .128, 14)
        m.panel(label(name, DEEP, WHITE, (96, 48)), (x, .9, .572), .147, .077)
        m.box(SILVER, (x, 2.264, .187), (.564, .046, .078))
        if not m.lod:
            m.bar(DARK, (x - .275, .9, .442), (x + .275, .9, .442), .046)
            m.box(OAK, (x, 1.212, .193), (.564, .037, .065))
    if m.lod < 2:
        for y in (2.273, 1.205):
            m.box(DARK, (0, y, .099), (2.5, .034, .168))


def tapeten(m):
    stock(m, "Mustertapeten   /   Kleister", (.25, .777, 1.154), wallpaper,
          (("Vlieskleister", "8,90"), ("Vlies pro Rolle", "22,95"), ("Musterbogen", "1,50")))
