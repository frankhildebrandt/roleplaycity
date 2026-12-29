"""Painted enamel signs with a different mark for each meeting place."""

from functools import lru_cache, partial
from math import cos, sin, tau

from PIL import Image, ImageDraw

from signs import age, text
from surfaces import BEAM, BRASS, IRON, OAK, PETROL, WINE

YELLOW, WHITE = "#FFD378", "#FFF2CD"


def emblem(d, kind, x, y):
    d.ellipse((x-84, y-84, x+84, y+84), outline=YELLOW, width=4)
    if kind == "shoe":
        d.arc((x-45, y-62, x+45, y+52), -28, 208, WHITE, width=21)
        for side in (-1, 1):
            d.rectangle((x+side*35-11, y-47, x+side*35+11, y-16), WHITE)
            for i in range(3):
                d.circle((x+side*(35-i*i*2), y-26+i*25), 5, WINE)
    elif kind == "apple":
        for side in (-1, 1):
            d.ellipse((x+side*19-35, y-28, x+side*19+35, y+53), WHITE)
        d.line((x, y-14, x-10, y-54), YELLOW, 9)
        d.polygon([(x, y-35), (x+19, y-57), (x+47, y-58), (x+34, y-38)], YELLOW)
    elif kind == "flower":
        for i in range(8):
            d.circle((x+42*sin(tau*i/8), y+42*cos(tau*i/8)), 15, WHITE)
        d.circle((x, y), 22, YELLOW)
    elif kind == "note":
        for u, v in ((x-29, y+38), (x+27, y+23)):
            d.ellipse((u-24, v-16, u+10, v+15), WHITE)
            d.line((u+6, v, u+6, v-75), WHITE, 9)
        d.line((x-27, y-32, x+37, y-48), WHITE, 19)
    elif kind == "tins":
        for i in range(3):
            for j in range(3-i):
                u, v = x+34*(j-1)+17*i, y+32-i*35
                d.rounded_rectangle((u-14, v-15, u+14, v+15), 3, WHITE)
                d.line((u-14, v, u+14, v), WINE, 7)
    elif kind == "waffle":
        d.rounded_rectangle((x-45, y-45, x+45, y+45), 12, WHITE)
        for offset in range(-30, 31, 20):
            d.line((x-37, y+offset, x+37, y+offset), "#685138", 5)
            d.line((x+offset, y-37, x+offset, y+37), "#685138", 5)
    else:
        for i in range(3):
            d.line([(x+t, y+25*(i-1)+10*sin(t*tau/65)) for t in range(-55, 56)], WHITE, 9)


@lru_cache
def artwork(kind, title, caption, colour):
    image = Image.new("RGB", (1024, 240), colour)
    d = ImageDraw.Draw(image)
    for margin, width in ((7, 5), (18, 2)):
        d.rounded_rectangle((margin, margin, 1023-margin, 239-margin), 20, outline=YELLOW, width=width)
    emblem(d, kind, 124, 120)
    text(d, (608, 88), title, min(101, 1140//len(title)), WHITE, 2)
    text(d, (608, 179), caption, min(41, 1180//len(caption)), YELLOW, 1)
    return age(image, 480)


def plaque(m, kind, title, caption, colour, width):
    h = width * .246
    image = partial(artwork, kind, title, caption, colour)
    m.framed(IRON, (0, -.046, h/2), (width, .092, h), image, (width-.052, h-.04), .009)
    if m.near:
        m.box(BEAM, (0, -.037, h+.028), (width+.08, .177, .056))
    if m.fine:
        for sign in (-1, 1):
            m.box(OAK, (sign*width*.4, .024, h/2), (.075, .048, h+.08))
            for z in (.047, h-.047):
                m.disc(BRASS, (sign*(width/2-.055), -.096, z), .017, .015, "+y", 10)


def board(*args):
    return lambda m: plaque(m, *args)


signs = {
    "windhuf": board("shoe", "HOF WINDHUF", "REITEN   /   PENSION   /   PFLEGE", WINE, 4.65),
    "kammer": board("shoe", "SATTELKAMMER", "PUTZZEUG    +    LEDER", WINE, 1.94),
    "renette": board("apple", "GOLDRENETTE", "MOSTEREI    /    SEIT 1936", "#3A5637", 4.35),
    "laden": board("apple", "HOFLADEN", "SAFT    +    GELEE", "#3A5637", 2.45),
    "farbenrain": board("flower", "FARBENRAIN", "BLUMEN ZUM SELBSTSCHNEIDEN", "#883E5C", 4.05),
    "luettentanz": board("note", "LÜTTENTANZ", "DIE DORFBÜHNE", "#13455A", 4.24),
    "wurf": board("tins", "DOSENWURF", "DREI WÜRFE    /    SECHS DOSEN", WINE, 2.65),
    "waffeln": board("waffle", "WAFFELBUDE", "ZIMT    +    ZUCKER", "#685138", 2.65),
    "schank": board("apple", "MOSTKRUG", "DIREKT VOM FASS", PETROL, 2.65),
    "klinkensiel": board("waves", "KLINKENSIEL", "SCHÖPFWERK    /    1894", PETROL, 3.75),
}
