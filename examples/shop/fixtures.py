"""Modular sales fixtures. One shelf bay is 1.20 metres wide."""

from math import cos, pi, sin

from PIL import Image, ImageDraw

from lettering import gull, text, waves
from model import BEECH, BLUE, BRASS, CREAM, FOAM, GOLD, INK, METAL, NAVY, OAK, SEA, WHITE, WOOD


def shelf(m):
    m.box(NAVY, (0, 0, .08), (1.19, .45, .16))
    m.box(BLUE, (0, .215, .835), (1.19, .05, 1.35))
    for x in (-.57, .57):
        m.box(OAK, (x, .177, .805), (.04, .07, 1.45), "detail")
        for i in range(14):
            m.box(WOOD, (x, .14, .23 + i * .09), (.013, .008, .028), "fine")
    for top in (.20, .54, .88, 1.22):
        m.box(BEECH, (0, -.025, top - .025), (1.2, .43, .05))
        m.box(NAVY, (0, -.238, top - .025), (1.198, .016, .054), "detail")
        m.box(BRASS, (0, -.249, top - .005), (1.198, .008, .009), "fine")
        m.box(CREAM, (0, -.249, top - .048), (1.198, .008, .005), "fine")
    m.box(SEA, (0, .172, 1.51), (1.2, .135, .068), "detail")
    m.solid("regal", (0, 0, .77), (1.2, .48, 1.54))


def cooler(m):
    image = Image.new("RGB", (864, 122), SEA)
    draw = ImageDraw.Draw(image)
    text(draw, 432, 64, "Kühl & frisch", 85, WHITE, "italic", 544)
    for x in (94, 770):
        for i in range(3):
            a = i * pi / 3
            dx, dy = cos(a) * 35, sin(a) * 35
            draw.line((x - dx, 61 - dy, x + dx, 61 + dy), FOAM, 6)
        draw.ellipse((x - 10, 51, x + 10, 71), CREAM)
    m.paint("frische", image)
    m.box(NAVY, (0, 0, .165), (1.56, .76, .33))
    m.box("#D0F0EE", (0, .322, 1.135), (1.53, .113, 1.635))
    m.box(BLUE, (0, 0, 1.976), (1.56, .767, .29))
    m.box(SEA, (0, -.364, 1.986), (1.539, .059, .233), "detail")
    m.print("frische", (0, -.395, 1.986), 1.454, .204)
    for side in (-1, 1):
        m.box(BLUE, (side * .752, 0, 1.0805), (.056, .747, 1.501))
        m.box(FOAM, (side * .738, -.379, 1.079), (.035, .023, 1.532), "detail")
        m.box(WHITE, (side * .703, -.31, 1.079), (.023, .017, 1.559), "fine")
    for top in (.36, .74, 1.12, 1.5):
        m.box(WHITE, (0, -.061, top - .022), (1.46, .661, .044))
        m.box(SEA, (0, -.389, top - .024), (1.482, .027, .063), "detail")
        m.box(FOAM, (0, -.378, top - .059), (1.406, .02, .014), "fine")
    m.box(INK, (0, -.381, .174), (1.408, .015, .18), "detail")
    for i in range(6):
        m.box(METAL, (0, -.394, .106 + .027 * i), (1.346, .019, .01), "fine")
    screen = Image.new("RGB", (128, 60), INK)
    text(ImageDraw.Draw(screen), 64, 30, "+4 °C", 38, FOAM)
    m.paint("display", screen)
    m.box(BLUE, (.55, -.408, .169), (.226, .041, .125), "fine")
    m.print("display", (.55, -.431, .169), .196, .091, "fine")
    m.solid("kuehlung", (0, 0, 1.06), (1.56, .795, 2.12))


def price(m, euros, colour, unit=""):
    image = Image.new("RGB", (288, 108), CREAM)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((2, 2, 285, 105), 9, outline=colour, width=6)
    d.rounded_rectangle((0, 0, 66, 107), 8, fill=colour)
    gull(d, 33, 39, 20, WHITE)
    waves(d, 10, 68, 47, GOLD, 3, 5)
    text(d, 177, 42 if unit else 54, euros + " €", 66, NAVY, width=197)
    if unit:
        text(d, 177, 84, unit, 22, NAVY, width=185)
    m.paint("preis", image)
    m.box(colour, (0, -.005, .029), (.15, .01, .058))
    m.print("preis", (0, -.0106, .029), .147, .055)
    m.box(WHITE, (0, -.005, .056), (.148, .012, .003), "fine")


def end_panel(m):
    m.box(NAVY, (0, 0, .086), (1.002, .055, .172))
    m.box(OAK, (0, 0, .825), (.987, .05, 1.369))
    for side in (-1, 1):
        m.box(WOOD, (side * .46, 0, .825), (.054, .061, 1.371), "detail")
        m.box(BRASS, (side * .46, -.036, .827), (.009, .013, 1.334), "fine")
    m.box(SEA, (0, 0, 1.51), (1.012, .056, .068), "detail")
    m.box(BLUE, (0, 0, .173), (1.012, .064, .034), "fine")
    m.solid("blende", (0, 0, .77), (.99, .056, 1.54))
