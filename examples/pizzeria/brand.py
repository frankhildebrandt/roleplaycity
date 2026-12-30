"""One gull, a glowing pizza sun and two waves, from gable to takeaway carton."""

from functools import partial
from math import pi, sin

from PIL import Image, ImageDraw

from examples.glow import sign as lit
from examples.kneipe.brand import text
from palette import (BRASS, BUTTER, COFFEE, CREAM, GOLD, HONEY, INK, LINEN, MOSS,
                     OAK, PEEL, PINE, RED, TOMATO, WINE)


def bird(draw, x, y, r):
    def polygon(colour, *points):
        draw.polygon([(x+u*r, y+v*r) for u, v in points], colour)

    def disc(a, b, size, colour):
        draw.ellipse((x+(a-size)*r, y+(b-size)*r, x+(a+size)*r, y+(b+size)*r), colour)

    disc(0, -.048, .76, PEEL)
    disc(0, -.048, .68, GOLD)
    for u, v in ((-.35, -.37), (.36, -.272), (-.026, -.532), (.24, .132), (-.31, .213)):
        disc(u, v, .103, RED)
    polygon(PINE, (-.92, .35), (.92, .35), (.62, .91), (-.61, .91))
    polygon(PINE, (-.99, -.46), (-.44, -.29), (-.04, -.04), (.33, -.425), (.98, -.632),
            (.54, -.28), (.26, .07), (.033, .25), (-.16, .21), (-.42, .015))
    polygon(LINEN, (-.99, -.46), (-.39, -.36), (-.04, -.137), (.29, -.501), (.98, -.632),
            (.48, -.35), (.16, .02), (-.087, .108), (-.42, -.14))
    disc(.08, .045, .12, LINEN)
    polygon(TOMATO, (.18, .018), (.34, .082), (.16, .093))
    disc(.106, .012, .023, PINE)
    for j in range(2):
        width = .77-j*.22
        draw.line([(x+r*width*(i/40-1), y+r*(.405+j*.192+.05*sin(i*pi/20)))
                   for i in range(81)], LINEN if j == 0 else GOLD, max(2, round(.058*r)))


def badge():
    image = Image.new("RGB", (512, 512), PINE)
    d = ImageDraw.Draw(image)
    for p, w in ((11, 8), (31, 3)):
        d.ellipse((p, p, 511-p, 511-p), outline=GOLD, width=w)
    bird(d, 256, 268, 223)
    return image


def fascia():
    image = Image.new("RGB", (1536, 352), PINE)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((13, 13, 1522, 338), 38, outline=GOLD, width=5)
    text(d, 768, 77, "P I Z Z E R I A", 65, GOLD, "sans")
    for x in (154, 1092):
        d.line((x, 74, x+290, 74), fill=GOLD, width=4)
        d.polygon([(x+135, 74), (x+145, 63), (x+155, 74), (x+145, 85)], GOLD)
    for y, colour in ((227, WINE), (217, LINEN)):
        text(d, 768, y, "GLUTMÖWE", 191, colour, width=1386)
    return image


def menu():
    image = Image.new("RGB", (544, 768), INK)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((9, 9, 534, 758), 12, outline=GOLD, width=4)
    text(d, 272, 78, "Glutmöwe", 78, CREAM, "script")
    text(d, 272, 153, "A U S   D E M   H O L Z O F E N", 24, GOLD, "sans")
    for i, (name, ingredients, price) in enumerate((
        ("Möwenrot", "Tomate, Mozzarella, Basilikum", "9,50"),
        ("Sturmflut", "Scharfe Salami, Chili, Oliven", "12,50"),
        ("Deichgrün", "Zucchini, Pesto, Rucola", "11,00"),
        ("Leuchtfeuer", "Paprika, Salsiccia, Knoblauch", "13,00"),
    )):
        y = 236+i*111
        d.line((39, y-44, 505, y-44), fill=MOSS, width=3)
        text(d, 41, y, name, 41, LINEN, align="lm")
        text(d, 499, y, price, 39, BUTTER, align="rm")
        text(d, 41, y+44, ingredients, 26, CREAM, "script", "lm", 448)
    text(d, 272, 698, "Täglich ab 17 Uhr", 39, GOLD, "script")
    return image


def crest(m):
    m.disc(BRASS, (0, 0, 0), .78, .135, "+y", 56)
    m.panel(lit(badge), (0, -.069, 0), 1.497, 1.497, circle=True)
    if m.near:
        m.disc(PINE, (0, .079, 0), .699, .043, "+y", 36)


def sign(m):
    m.framed(BRASS, (0, 0, 0), (5.54, .194, 1.326), lit(fascia), (5.42, 1.24), .031)
    if m.near:
        for x in (-2.67, 2.67):
            for z in (-.556, .556):
                m.disc(GOLD, (x, -.101, z), .026, .019, "+y", 12)


def plate(m, caption):
    def print_plate():
        image = Image.new("RGB", (448, 120), PINE)
        d = ImageDraw.Draw(image)
        d.rounded_rectangle((6, 6, 441, 113), 14, outline=GOLD, width=4)
        text(d, 224, 55, caption, 65, LINEN, "slab", width=394)
        return image

    m.framed(BRASS, (0, 0, 0), (1.284, .067, .363), print_plate, (1.224, .324), .013)
    if m.near:
        for x in (-.561, .561):
            m.disc(HONEY, (x, -.036, 0), .012, .01, "+y", 9)


PLATES = {"schild_"+key: partial(plate, caption=caption) for key, caption in (
    ("kueche", "Küche"), ("keller", "Weinkeller"), ("wc", "WC"), ("buero", "Büro"),
    ("umkleide", "Umkleide"), ("kuehlraum", "Kühlraum"),
)}


def board(m):
    m.solid("frame", (0, 0, .72), (.87, .59, 1.44))
    for side in (-1, 1):
        for x in (-.41, .41):
            m.box(OAK, (x, side*.153, .714), (.073, .071, 1.45), .012, turn=(side*10, 0, 0))
        m.box(COFFEE, (0, side*.237, .276), (.849, .076, .075))
    m.framed(HONEY, (0, -.218, .87), (.805, .064, 1.08), menu, (.728, 1.016), .011)
    m.disc(BRASS, (0, 0, 1.408), .047, .946, "+x", 12)


def carton(m):
    def box_art():
        image = Image.new("RGB", (320, 320), CREAM)
        d = ImageDraw.Draw(image)
        d.rectangle((6, 6, 313, 313), outline=RED, width=7)
        d.ellipse((57, 27, 263, 233), PINE)
        bird(d, 160, 137, 97)
        text(d, 160, 267, "GLUTMÖWE", 38, WINE, width=271)
        return image

    m.box(HONEY, (0, 0, .022), (.405, .405, .044), .003)
    lid = m.box(CREAM, (0, 0, .051), (.417, .417, .014), .003)
    if m.near:
        m.top(lid, box_art)
        m.box(RED, (0, -.205, .026), (.117, .008, .041))
        if m.fine:
            for x in (-.14, .14):
                m.disc(COFFEE, (x, -.204, .024), .009, .004, "+y", 16)
                m.box(CREAM, (x, -.204, .04), (.081, .006, .006), .002)
            for x in (-.039, .039):
                m.disc(CREAM, (x, -.21, .027), .005, .003, "+y", 12)


def wall_menu(m):
    m.framed(OAK, (0, 0, 0), (1.067, .055, 1.464), menu, (.979, 1.382), .016)
    if m.near:
        m.box(HONEY, (0, -.048, -.709), (1.131, .117, .057), .009)
        if m.fine:
            m.box(LINEN, (.178, -.074, -.664), (.123, .021, .021), .004)
            m.box(PEEL, (.307, -.074, -.664), (.109, .021, .021), .004)


def vintage(m):
    def print_card():
        image = Image.new("RGB", (640, 384), WINE)
        d = ImageDraw.Draw(image)
        d.rounded_rectangle((11, 11, 628, 372), 27, outline=GOLD, width=5)
        text(d, 320, 86, "Fassprobe", 84, LINEN, "script")
        text(d, 320, 183, "ROTER KAI", 72, GOLD, width=510)
        text(d, 320, 265, "S P Ä T B U R G U N D E R", 35, LINEN, "sans")
        text(d, 320, 324, "Jahrgang 2022", 37, CREAM, "script")
        return image

    m.framed(HONEY, (0, 0, 0), (1.436, .078, .894), print_card, (1.334, .801), .012)
    if m.near:
        for x in (-.68, .68):
            m.disc(BRASS, (x, -.042, 0), .016, .018, "+y", 9)
