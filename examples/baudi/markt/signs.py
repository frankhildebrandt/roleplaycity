"""Double-sided aisle markers and eight original endcap illustrations."""

from functools import lru_cache

from printshop import (AMBER, BIRCH, BLUE, CEDAR, DARK, DEEP, GOLD, INK, MINT, OAK, PAPER, PETROL, RED,
                       SILVER, SKY, STEEL, WALNUT, WHITE, canvas, label, striped, text)

DEPARTMENTS = (
    ("holz", "Holz", "Balken · Bretter · Zuschnitt", "Fichtenlatte", "2,40 m", "3,95", OAK),
    ("bau", "Baustoffe", "Steine · Mörtel · Dämmung", "Hochlochziegel", "je Stück", "1,29", RED),
    ("boden", "Boden & Wand", "Fliesen · Filz · Vinyl", "Feinsteinzeug", "60 × 60 cm", "14,90", SKY),
    ("farbe", "Farben", "Lacke · Pinsel · Tapeten", "Farbroller", "25 cm", "8,49", MINT),
    ("werkzeug", "Werkzeug", "Maschinen · Arbeitsschutz", "Akkuschrauber", "18 V", "79,90", GOLD),
    ("eisen", "Eisenwaren", "Schrauben · Beschläge · Dübel", "Sechskantmutter", "M 10 · 50 Stück", "5,90", SILVER),
    ("elektro", "Elektro", "Leuchten · Kabel · Steckdosen", "LED-Lampe", "E 27 · 8 W", "4,95", AMBER),
    ("wasser", "Bad & Wasser", "Armaturen · Rohre · Duschen", "Einhebelmischer", "Chrom", "44,95", BLUE),
)


def icon(d, kind):
    """Illustrate each offer on a common 384-pixel grid."""
    d.ellipse((35, 40, 349, 354), PAPER)
    if kind == "holz":
        for i in range(3):
            y = 110 + 59 * i
            d.polygon([(76, y + 44), (268, y - 51), (315, y - 34), (126, y + 63)], BIRCH)
            d.polygon([(126, y + 63), (315, y - 34), (315, y + 10), (126, y + 107)], CEDAR)
            d.polygon([(76, y + 44), (126, y + 63), (126, y + 107), (76, y + 88)], OAK)
            d.line((97, y + 43, 268, y - 39), OAK, 4)
    elif kind == "bau":
        d.polygon([(60, 148), (235, 83), (323, 135), (152, 206)], "#feaa68")
        d.polygon([(60, 148), (152, 206), (152, 306), (60, 249)], "#a63b29")
        d.polygon([(152, 206), (323, 135), (323, 234), (152, 306)], RED)
        for i in range(5):
            for j in range(3):
                x, y = 93 + 32 * i + 23 * j, 146 - 12 * i + 14 * j
                d.polygon([(x, y), (x + 19, y - 7), (x + 31, y), (x + 12, y + 7)], WALNUT)
    elif kind == "boden":
        for i, c in enumerate((INK, PETROL, MINT)):
            y = 223 - 35 * i
            d.polygon([(55, y), (192, y - 74), (330, y), (192, y + 74)], c)
            d.line((55, y + 2, 192, y + 76, 330, y + 2), SILVER, 6)
        for x, y in ((135, 154), (248, 154), (192, 123), (192, 184)):
            d.polygon([(x - 34, y), (x, y - 18), (x + 34, y), (x, y + 18)], WHITE)
    elif kind == "farbe":
        d.line((193, 252, 193, 214, 295, 188, 295, 126, 257, 126), DARK, 14)
        d.rounded_rectangle((76, 85, 270, 167), 17, PETROL)
        d.rounded_rectangle((76, 85, 114, 167), 17, DEEP)
        d.rounded_rectangle((169, 235, 217, 322), 14, GOLD)
        for x, y in ((150, 200), (191, 186), (237, 211)):
            d.rounded_rectangle((x, 145, x + 17, y), 9, PETROL)
    elif kind == "werkzeug":
        d.polygon([(198, 155), (245, 155), (273, 272), (217, 272)], DARK)
        d.rounded_rectangle((167, 257, 297, 299), 13, INK)
        d.rectangle((191, 266, 270, 280), PETROL)
        d.rounded_rectangle((55, 120, 147, 133), 4, STEEL)
        d.rounded_rectangle((92, 102, 171, 152), 9, INK)
        d.rounded_rectangle((144, 84, 297, 177), 28, PETROL)
        d.rectangle((136, 95, 169, 159), DEEP)
        for x in range(223, 270, 14):
            d.line((x, 139, x + 9, 112), MINT, 6)
    elif kind == "eisen":
        for y, c in ((207, STEEL), (176, INK)):
            d.regular_polygon((192, y, 122), 6, rotation=10, fill=c)
        d.regular_polygon((192, 176, 113), 6, rotation=10, fill=SILVER)
        d.ellipse((124, 108, 260, 244), INK)
        d.ellipse((135, 134, 249, 242), PAPER)
    elif kind == "elektro":
        d.rounded_rectangle((157, 213, 227, 314), 18, INK)
        d.ellipse((97, 72, 287, 254), GOLD)
        d.line((177, 235, 149, 151, 192, 183, 235, 151, 207, 235), WHITE, 11)
        for y in range(260, 297, 15):
            d.line((152, y, 230, y - 6), STEEL, 9)
    else:
        d.rounded_rectangle((204, 89, 265, 290), 12, STEEL)
        d.rounded_rectangle((93, 150, 242, 188), 9, SILVER)
        d.rounded_rectangle((178, 281, 288, 304), 10, SILVER)
        d.rectangle((93, 182, 128, 205), DARK)
        d.rounded_rectangle((114, 77, 269, 104), 9, SILVER)
        d.polygon([(88, 265), (110, 224), (132, 265)], SKY)
        d.ellipse((88, 246, 132, 288), SKY)


@lru_cache
def poster(index):
    kind, _, _, name, unit, value, color = DEPARTMENTS[index]
    image, d = canvas(384, 576, color)
    icon(d, kind)
    d.rectangle((0, 378, 383, 575), WHITE)
    text(d, (192, 417), name, 34, INK, 355, 8)
    text(d, (192, 457), unit, 25, PETROL)
    text(d, (192, 525), value + " €", 70, DEEP, 355, 8)
    return image


@lru_cache
def header(index):
    _, title, products, *_ = DEPARTMENTS[index]
    image, d = canvas(768, 192, PETROL)
    d.polygon(((0, 0), (206, 0), (169, 192), (0, 192)), GOLD)
    text(d, (92, 95), f"{index + 1:02d}", 119, INK, 160, 8)
    text(d, (480, 68), title, 88, WHITE, 536, 8)
    text(d, (480, 150), products, 34, PAPER, 540, 2)
    return image


def marker(m, index):
    m.solid("stand", (0, 1.25, 0), (1.51, 2.5, .15))
    m.box(DEEP, (0, 1.26, 0), (1.46, 2.52, .13))
    m.box(PETROL, (0, 3.36, 0), (3.24, .81, .162), front=header(index), back=header(index))
    for x in (-.70, .70):
        m.box(DARK, (x, 1.49, 0), (.091, 2.98, .145))
    m.panel(poster(index), (0, 1.424, .073), 1.23, 1.845)
    if m.lod < 2:
        m.box(GOLD, (0, 2.50, 0), (1.53, .082, .17))
        m.box(GOLD, (0, 3.779, 0), (3.25, .039, .165))
        m.box(DARK, (0, .185, .031), (1.53, .37, .246),
              front=label("ANGEBOT", GOLD, INK))
    if m.lod == 0:
        for x in (-.696, .696):
            m.box(GOLD, (x, .286, .082), (.112, .572, .089), front=striped())
            m.bar(SILVER, (x, 2.43, .047), (x, 2.43, .082), .025)
        m.box(SILVER, (0, 2.382, .108), (1.31, .035, .093))
        m.box(WHITE, (0, 2.359, .133), (1.27, .014, .039))
