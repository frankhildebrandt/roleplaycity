"""Small original illustrations for food packaging in the Lindenholm market."""

from math import cos, sin, tau

from PIL import Image, ImageDraw

from lettering import ear, gull, sailboat, text, waves
from model import BLUE, CORAL, CREAM, FOAM, GOLD, NAVY, RED, SEA, WHITE

BERRY = "#952448"
LEAF = "#538044"
PLUM = "#663452"
CHOCOLATE = "#622F24"


def orchard(d):
    d.ellipse((64, 106, 133, 188), BERRY)
    d.ellipse((91, 100, 163, 187), RED)
    d.ellipse((68, 105, 121, 177), RED)
    d.line((111, 121, 124, 81), CHOCOLATE, 7)
    d.ellipse((82, 81, 115, 98), LEAF)
    d.arc((76, 115, 123, 177), 192, 259, CREAM, 5)


def berries(d):
    for x, y, r in ((136, 124, 36), (91, 143, 42)):
        d.ellipse((x - r, y - r, x + r, y + r), BERRY)
        d.ellipse((x - r, y - r, x + r - 9, y + r - 8), RED)
        for k in range(5):
            angle = tau / 5 * k
            u, v = x + .59 * r * cos(angle), y + .5 * r * sin(angle)
            d.ellipse((u, v, u + 4, v + 7), GOLD)
        d.polygon([(x - 26, y - r - 11), (x, y - r), (x + 23, y - r - 17), (x + 16, y - r + 11),
                   (x, y - r + 7), (x - 21, y - r + 18)], LEAF)


def dunes(d):
    d.ellipse((70, 77, 161, 168), GOLD)
    d.polygon([(0, 170), (69, 130), (152, 162), (224, 135), (224, 196), (0, 196)], "#99BF60")
    d.polygon([(0, 137), (72, 179), (177, 152), (224, 190), (224, 200), (0, 200)], LEAF)
    gull(d, 52, 94, 20)
    gull(d, 179, 110, 14)
    d.rectangle((106, 123, 155, 159), CREAM)
    d.polygon([(98, 124), (131, 98), (164, 124)], RED)
    d.rectangle((122, 138, 139, 158), BLUE)


def coffee(d):
    for x, y in ((81, 144), (140, 123)):
        d.ellipse((x - 25, y - 41, x + 25, y + 41), fill="#89472D", outline=GOLD, width=4)
        d.line([(x + 6 * sin(t / 9), y + t) for t in range(-38, 39)], CREAM, 4)
    for x in (41, 186):
        d.line((x, 118, x, 159), GOLD, 3)


def shells(d):
    for x, y in ((112, 111), (70, 160), (156, 162)):
        d.pieslice((x - 43, y - 16, x + 43, y + 60), 191, 349, fill=GOLD, outline=CHOCOLATE, width=2)
        for i in range(-2, 3):
            d.line((x, y + 17, x + 32 * sin(i * .49), y + 19 - 32 * cos(i * .49)), CREAM, 3)


def oats(d):
    d.ellipse((54, 80, 170, 196), RED)
    for x, y in ((85, 138), (112, 125), (139, 138)):
        ear(d, x, y, 42, CREAM)


def coast(d):
    d.ellipse((80, 79, 166, 165), GOLD)
    sailboat(d, 109, 162, 46, NAVY, RED, SEA)
    for y in (178, 191):
        waves(d, 39, y, 145, SEA, 4, 5)
    gull(d, 65, 103, 14)


def tea(d):
    for side in (-1, 1):
        d.line((112, 187, 112 + side * 43, 82), LEAF, 5)
        for i in range(3):
            x = 112 + side * (18 + i * 13)
            y = 154 - i * 30
            d.ellipse((x - 16, y - 19, x + 4, y - 2), LEAF)
            d.ellipse((x - 15, y - 6, x + 16, y + 23), CORAL, outline=RED, width=2)
            d.ellipse((x - 8, y - 1, x - 1, y + 6), GOLD)


# Paper, ink, accent, name, variety, contents, illustration.
LABELS = {
    "muesli": (GOLD, NAVY, RED, "Deichgold", "MÜSLI", "Knusper • 375 g", oats),
    "kakao": ("#924933", CREAM, GOLD, "Klabauter", "KAKAO", "Feinherb • 250 g", coast),
    "nudeln": (RED, CREAM, GOLD, "Kutterküche", "MUSCHELN", "Pasta • 500 g", shells),
    "kaffee": (NAVY, CREAM, GOLD, "Kai N° 7", "KAFFEE", "Röstung • 250 g", coffee),
    "tee": ("#89B98C", NAVY, CREAM, "Dünentee", "SANDDORN", "20 Beutel • 40 g", tea),
    "salz": (FOAM, NAVY, SEA, "Gischt", "MEERSALZ", "Fein • 250 g", coast),
    "konfituere": (BERRY, CREAM, GOLD, "Heckenrot", "ERDBEERE", "Konfitüre • 300 g", berries),
    "milch": (BLUE, WHITE, FOAM, "Weideland", "VOLLMILCH", "3,5 % Fett • 1 l", dunes),
    "apfelsaft": ("#A8C94D", NAVY, CREAM, "Obsthof", "APFELSAFT", "Naturtrüb • 1 l", orchard),
    "wasser": ("#4BB6D3", NAVY, CREAM, "Seequell", "WASSER", "Still • 750 ml", coast),
    "joghurt": (SEA, WHITE, GOLD, "Weideland", "NATUR", "Joghurt • 250 g", dunes),
    "beerenjoghurt": (PLUM, WHITE, CORAL, "Weideland", "BEERE", "Joghurt • 250 g", berries),
}


def label(key):
    paper, ink, accent, title, variety, contents, picture = LABELS[key]
    image = Image.new("RGB", (224, 304), paper)
    d = ImageDraw.Draw(image)
    d.rectangle((5, 6, 218, 297), outline=accent, width=3)
    text(d, 112, 44, title, 44, ink, "italic", 194)
    d.rounded_rectangle((14, 71, 209, 201), radius=42, fill=CREAM)
    picture(d)
    d.rectangle((0, 70, 13, 209), paper)
    d.rectangle((210, 70, 223, 209), paper)
    text(d, 112, 232, variety, 33, ink, width=192)
    text(d, 112, 273, contents, 20, ink, width=195)
    return image


def back(key):
    paper, ink, accent, title, variety, contents, _ = LABELS[key]
    image = Image.new("RGB", (160, 192), paper)
    d = ImageDraw.Draw(image)
    text(d, 80, 28, title, 29, ink, "serif", 143)
    text(d, 80, 60, variety, 19, accent, width=141)
    text(d, 80, 87, contents, 16, ink, width=146)
    d.rectangle((17, 108, 143, 168), WHITE)
    for i in range(20, 138, 5):
        d.line((i, 114, i, 160), NAVY, 1 + ord(key[i % len(key)]) % 4)
    return image
