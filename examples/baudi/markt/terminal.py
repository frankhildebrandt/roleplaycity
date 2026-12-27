"""Static checkout screens, keypad and paper receipt. The customer stands at +Z."""

from functools import lru_cache

from printshop import (BLACK, DARK, DEEP, GOLD, ICE, INK, MINT, PAPER, PETROL, RED, SILVER, STEEL,
                       WHITE, canvas, label, text)


@lru_cache
def checkout(staff):
    image, d = canvas(384, 218, ICE if staff else PETROL)
    if staff:
        d.rectangle((0, 0, 384, 43), DEEP)
        text(d, (192, 22), "K A S S E", 22)
        for i, words in enumerate(("Artikel", "Menge", "Preis")):
            text(d, (61 + i * 127, 69), words, 20, DEEP)
        for i in range(3):
            y = 95 + 22 * i
            d.line((15, y, 367, y), SILVER, 2)
        d.rectangle((0, 163, 384, 218), PETROL)
        text(d, (192, 189), "Summe       0,00 €", 27, WHITE)
    else:
        text(d, (192, 72), "Moin!", 76, GOLD, 317, 8)
        text(d, (192, 157), "Willkommen bei Baudi", 28, WHITE, 340)
        d.rectangle((0, 204, 383, 218), GOLD)
    return image


@lru_cache
def receipt():
    image, d = canvas(92, 152, PAPER)
    text(d, (46, 17), "Baudi", 20, DEEP, 79, 8)
    for i, width in enumerate((70, 53, 67, 45, 70, 34, 64)):
        d.line((9, 37 + 9 * i, width, 37 + 9 * i), INK, 3)
    for i in range(20):
        d.line((8 + 4 * i, 113, 8 + 4 * i, 141), BLACK, 1 + i % 3)
    return image


def terminal(m):
    m.box(DARK, (0, .032, 0), (.461, .064, .342))
    m.box(BLACK, (0, .213, 0), (.074, .321, .071))
    m.box(BLACK, (0, .387, 0), (.515, .322, .075))
    m.panel(checkout(False), (0, .39, .041), .466, .266)
    with m.frame(yaw=180):
        m.panel(checkout(True), (0, .39, .041), .466, .266)
    if m.lod == 2:
        return
    m.box(STEEL, (0, .15, .043), (.109, .057, .045))
    m.box(DARK, (-.111, .123, -.075), (.168, .118, .177))
    m.box(BLACK, (-.111, .184, -.061), (.13, .008, .041))
    with m.frame((-.111, .229, -.046), pitch=-18):
        m.box(WHITE, (0, 0, 0), (.094, .117, .003), front=receipt(), back=receipt())
    if not m.lod:
        for i in range(6):
            for j in range(3):
                color = (MINT, GOLD, RED)[j] if i == 0 else ICE
                m.box(color, (.007 + .037 * i, .073, -.141 + .034 * j), (.031, .018, .027))
        m.box(MINT, (.209, .248, .039), (.038, .006, .004))
        m.box(PETROL, (0, .23, 0), (.508, .013, .081))


def kartenleser(m):
    m.box(BLACK, (0, .036, 0), (.133, .072, .152))
    with m.frame((0, .109, 0), pitch=-58):
        m.box(DARK, (0, 0, 0), (.165, .249, .055))
        if m.lod == 2:
            return
        m.panel(label("Karte", PETROL, WHITE, (96, 64)), (0, .059, .031), .124, .08)
        if m.lod == 0:
            for i in range(3):
                for j in range(4):
                    color = (RED, GOLD, MINT)[i] if j == 0 else SILVER
                    m.box(color, ((i - 1) * .042, -.093 + .028 * j, .032), (.035, .021, .011))
