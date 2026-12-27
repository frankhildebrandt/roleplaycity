"""Store wayfinding. All wall-mounted panels face the customer at local +Z in the game."""

from functools import lru_cache

from PIL import Image, ImageDraw

from grafik import text

TEAL, NAVY, GOLD, PAPER = "#075d5c", "#143843", "#ffba32", "#fff8e9"


def symbol(d, icon):
    """Pictograms share the square to the left of the lettering."""
    def line(points, w=8):
        d.line(points, fill=NAVY, width=w, joint="curve")

    if icon == "box":
        line([(44, 71), (103, 44), (160, 71), (160, 135), (103, 165), (44, 135), (44, 71),
              (103, 98), (160, 71)])
        line([(103, 98), (103, 161)])
        line([(74, 59), (131, 84), (131, 107)])
    elif icon == "plant":
        d.ellipse((63, 107, 145, 128), NAVY)
        d.polygon(((65, 117), (144, 117), (132, 162), (76, 162)), NAVY)
        line([(102, 120), (102, 84)])
        d.polygon(((104, 93), (108, 61), (131, 43), (163, 40), (155, 74), (137, 88)), NAVY)
        d.polygon(((96, 102), (63, 99), (45, 80), (41, 58), (70, 60), (89, 73)), NAVY)
    elif icon == "office":
        d.rounded_rectangle((47, 49, 157, 125), 8, outline=NAVY, width=9)
        line([(102, 124), (102, 150)])
        line([(67, 151), (137, 151)])
    elif icon == "wc":
        text(d, 102, 104, "WC", 78, NAVY, width=144)
    elif icon == "team":
        d.ellipse((79, 43, 125, 89), NAVY)
        d.rounded_rectangle((58, 95, 147, 151), 24, fill=NAVY)
        d.rectangle((95, 110, 108, 132), GOLD)
    else:
        line([(50, 154), (50, 47), (114, 47), (114, 70)])
        line([(114, 130), (114, 154), (50, 154)])
        line([(75, 101), (161, 101)], 13)
        line([(133, 70), (163, 101), (133, 132)], 13)


@lru_cache
def print_face(label, icon, ratio):
    w = round(204*ratio)
    image = Image.new("RGB", (w, 204), TEAL)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 203, 203), GOLD)
    symbol(d, icon)
    text(d, (w+204)/2, 102, label, 117, PAPER, width=w-305)
    return image


def panel(m, label, icon, width, height):
    """Bottom-centred mounting plate, with the graphic retained at all three distances."""
    m.images["druck"] = print_face(label, icon, width/height)
    m.box("navy", (0, -.053, height/2), (width, .106, height))
    m.panel("druck", (0, -.112, height/2), width-.032, height-.032)
    if m.lod < 2:
        for z in (.004, height-.004):
            m.box("silver", (0, -.069, z), (width+.009, .116, .018))
    if m.lod == 0:
        for s in (-1, 1):
            m.box("silver", (s*(width/2-.003), -.063, height/2), (.018, .123, height-.011))


def kunden_wc(m):
    panel(m, "Kunden-WC", "wc", 1.954, .36)


def team_wc(m):
    panel(m, "Mitarbeiter-WC", "team", 2.143, .36)


def buero(m):
    panel(m, "Büro", "office", 1.501, .36)


def personal(m):
    panel(m, "Personal", "team", 1.832, .4)


def garten(m):
    panel(m, "GARTEN", "plant", 4.218, .861)


def lagerweg(m):
    panel(m, "LAGER", "box", 4.03, .849)


def flur(m):
    panel(m, "Kunden-WC  ·  Büro", "wc", 4.416, .684)


def ausgang(m):
    panel(m, "AUSGANG", "exit", 4.13, .79)


def eingang(m):
    image = Image.new("RGB", (960, 100), NAVY)
    d = ImageDraw.Draw(image)
    text(d, 480, 50, "E I N G A N G", 71, PAPER)
    for x in (93, 867):
        d.line(((x-37, 32), (x, 65), (x+37, 32)), fill=GOLD, width=15, joint="curve")
    m.images["willkommen"] = image
    m.box("navy", (0, -.017, .191), (3.726, .034, .382))
    m.panel("willkommen", (0, -.041, .191), 3.667, .363)
    if m.lod < 2:
        m.box("gold", (0, -.041, .013), (3.724, .018, .026))
    if not m.lod:
        for s in (-1, 1):
            m.box("gold", (s*1.854, -.042, .197), (.026, .016, .361))
