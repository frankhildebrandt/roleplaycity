"""Neighbourhood noticeboard beside the bakery's shared table."""

from functools import lru_cache

from printshop import (BIRCH, DARK, DEEP, GOLD, INK, MINT, OAK, PAPER, PETROL, RED, SKY, WHITE, canvas,
                       label, text, wood)


@lru_cache
def notice(name, words, background):
    image, d = canvas(220, 184, background)
    d.rectangle((15, 20, 205, 24), PETROL)
    text(d, (110, 53), name, 25, INK, 192, 8)
    for j, line in enumerate(words):
        text(d, (110, 89 + j * 25), line, 19, DEEP, 191)
    for x in range(24, 209, 24):
        d.line((x, 156, x, 184), INK, 2)
    return image


def pinnwand(m):
    m.solid("tafel", (0, 1.121, 0), (2.17, 2.242, .52))
    for x in (-.973, .973):
        m.box(DARK, (x, .463, 0), (.094, .926, .112))
        m.box(DEEP, (x, .058, 0), (.189, .116, .576))
    m.box(OAK, (0, 1.328, 0), (2.161, 1.239, .161), front=wood(OAK))
    title = label("Nachbarschaft", PETROL, WHITE, (512, 92))
    m.box(PETROL, (0, 2.093, 0), (2.177, .356, .192), front=title, back=title)
    if m.lod == 2:
        return
    notes = (
        ("Restholz", ("Zu verschenken", "Am Zuschnitt"), PAPER),
        ("Helfer gesucht", ("Regal aufbauen", "Heute am Markt"), MINT),
        ("Kurs", ("Nistkasten bauen", "10 Uhr · Werkstatt"), WHITE),
        ("Tausch", ("Biete Akkus", "Suche Werkzeug"), SKY),
        ("Wer hat Zeit?", ("Gartenprojekt", "Am Silbersee"), WHITE),
        ("Stammtisch", ("Jeden Freitag", "Hier um 16 Uhr"), GOLD),
    )
    for i, card in enumerate(notes):
        x, y = (i % 3 - 1) * .652, 1.611 - (i // 3) * .544
        with m.frame((x, y, .096), roll=4 if i % 2 else -6):
            m.box(WHITE, (0, 0, 0), (.557, .456, .01), front=notice(*card))
            if not m.lod:
                m.bar(RED, (0, .203, .002), (0, .203, .024), .017, 8)
    if not m.lod:
        m.box(BIRCH, (0, .699, .053), (2.19, .062, .286), top=wood())
