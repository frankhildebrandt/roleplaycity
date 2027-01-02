"""Modular sales fixtures. One shelf bay is 1.20 metres wide."""

from math import cos, pi, sin

from PIL import Image, ImageDraw

from finishes import grain, perforations
from lettering import gull, text, waves
from model import BEECH, BLUE, BRASS, CREAM, FOAM, GOLD, INK, METAL, NAVY, OAK, SEA, WHITE, WOOD


def shelf(m):
    m.paint("shelf", grain(BEECH))
    m.paint("back", perforations(BLUE, 32, 36))
    post = grain(OAK, vertical=True).resize((32, 560))
    draw = ImageDraw.Draw(post)
    for y in range(20, 553, 35):
        draw.rounded_rectangle((10, y, 22, y + 13), 4, WOOD, BEECH)
    m.paint("post", post)
    m.box(NAVY, (0, 0, .08), (1.19, .45, .16))
    m.box("back", (0, .215, .835), (1.19, .05, 1.35))
    for x in (-.57, .57):
        m.box(OAK, (x, .177, .805), (.04, .07, 1.45), "detail")
        m.print("post", (x, .141, .805), .04, 1.45, "fine")
    for top in (.20, .54, .88, 1.22):
        m.box("shelf", (0, -.025, top - .025), (1.2, .43, .05))
        m.box(NAVY, (0, -.238, top - .025), (1.198, .016, .054), "fine", edge=.004)
        m.box(NAVY, (0, -.238, top - .025), (1.198, .016, .054), "mid")
        m.box(BRASS, (0, -.249, top - .005), (1.182, .008, .009), "fine")
        m.box(CREAM, (0, -.249, top - .048), (1.182, .008, .005), "fine")
    m.box(SEA, (0, .172, 1.51), (1.2, .135, .068), "detail")
    m.solid("regal", (0, 0, .77), (1.2, .48, 1.54))


def cooler(m, title="Kühl & frisch"):
    image = Image.new("RGB", (864, 122), SEA)
    draw = ImageDraw.Draw(image)
    text(draw, 432, 64, title, 85, WHITE, "italic", 544)
    for x in (94, 770):
        for i in range(3):
            a = i * pi / 3
            dx, dy = cos(a) * 35, sin(a) * 35
            draw.line((x - dx, 61 - dy, x + dx, 61 + dy), FOAM, 6)
        draw.ellipse((x - 10, 51, x + 10, 71), CREAM)
    m.paint("frische", image)
    m.box(NAVY, (0, 0, .165), (1.56, .76, .33))
    m.paint("vent", perforations("#D0F0EE", 38, 42))
    m.box("vent", (0, .322, 1.135), (1.53, .113, 1.635))
    m.eased(BLUE, (0, 0, 1.976), (1.56, .767, .29), .027)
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
        for x in (-.68, .68):
            m.box(METAL, (x, .062, top - .063), (.027, .435, .044), "fine")
    m.box(INK, (0, -.381, .174), (1.408, .015, .18), "detail")
    for i in range(6):
        m.box(METAL, (0, -.394, .106 + .027 * i), (1.346, .019, .01), "fine")
    screen = Image.new("RGB", (128, 60), INK)
    text(ImageDraw.Draw(screen), 64, 30, "+4 °C", 38, FOAM)
    m.paint("display", screen)
    m.box(BLUE, (.55, -.408, .169), (.226, .041, .125), "fine", edge=.012)
    m.print("display", (.55, -.431, .169), .196, .091, "fine")
    m.solid("kuehlung", (0, 0, 1.06), (1.56, .795, 2.12))


def price(m, amount, colour, unit=""):
    image = Image.new("RGB", (288, 108), CREAM)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((2, 2, 285, 105), 9, outline=colour, width=6)
    d.rounded_rectangle((0, 0, 66, 107), 8, fill=colour)
    gull(d, 33, 39, 20, WHITE)
    waves(d, 10, 68, 47, GOLD, 3, 5)
    text(d, 177, 42 if unit else 54, amount, 66, NAVY, width=197)
    if unit:
        text(d, 177, 84, unit, 22, NAVY, width=185)
    m.paint("preis", image)
    m.eased(colour, (0, -.005, .029), (.15, .01, .058), .002)
    m.print("preis", (0, -.011, .029), .146, .054)
    m.box(WHITE, (0, -.005, .058), (.144, .012, .002), "fine")


def end_panel(m):
    m.box(NAVY, (0, 0, .086), (1.002, .055, .172))
    m.paint("oak", grain(OAK, vertical=True))
    m.box("oak", (0, 0, .825), (.987, .05, 1.369))
    for side in (-1, 1):
        m.box(WOOD, (side * .46, 0, .825), (.054, .061, 1.371), "detail")
        m.box(BRASS, (side * .46, -.036, .827), (.009, .013, 1.334), "fine")
    m.box(SEA, (0, 0, 1.51), (1.012, .056, .068), "fine", edge=.008)
    m.box(SEA, (0, 0, 1.51), (1.012, .056, .068), "mid")
    m.box(BLUE, (0, 0, .173), (1.012, .064, .034), "fine")
    m.solid("blende", (0, 0, .77), (.99, .056, 1.54))
