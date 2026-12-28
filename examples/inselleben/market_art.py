"""Hand-painted signs and individual price tickets. The same artwork serves every LOD."""

from functools import cache
from math import cos, sin

from PIL import Image, ImageDraw

from .finishes import CREAM, GOLD, HONEY, INK, OAK, SEA, TEAL, WHITE, lettering
from .flowers import PINK, SUN, petals

PRODUCE = (("Äpfel", "2,40", "#D43832"), ("Birnen", "2,80", "#A9BD4A"),
           ("Pfirsiche", "3,60", "#FF9D22"), ("Pflaumen", "3,20", "#694479"))
BOUQUETS = (("Rosen", "6,50"), ("Strauß", "8,00"), ("Gartenmix", "7,50"), ("Wiesenstrauß", "5,00"))


def sprig(d, x, y, mirror, ink):
    d.line([(x, y), (x+mirror*16, y-18), (x+mirror*35, y-51)], ink, 3)
    for i in (0, 1, 2):
        u, v = x+mirror*(7+11*i), y-7-17*i
        d.polygon([(u, v), (u-12*mirror, v-10), (u-9*mirror, v-24), (u, v-16)], ink)
        d.polygon([(u, v), (u+18*mirror, v), (u+28*mirror, v-7), (u+12*mirror, v-9)], ink)


@cache
def nameplate(flowers):
    ground = TEAL if flowers else "#9C372C"
    image = Image.new("RGB", (542, 110), ground)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((5, 5, 536, 104), 15, outline=CREAM, width=3)
    d.rounded_rectangle((11, 11, 530, 98), 12, outline=GOLD)
    for s in (-1, 1):
        sprig(d, 270+s*188, 81, s, CREAM)
    lettering(d, (271, 55), "Inselblüten" if flowers else "Obst vom Deich", 57, WHITE, 332, "bold")
    return image


@cache
def apron(flowers):
    image = Image.new("RGB", (386, 132), CREAM)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((6, 6, 379, 125), 21, outline=OAK, width=3)
    d.rounded_rectangle((11, 11, 374, 120), 17, outline=HONEY)
    if flowers:
        for i in range(3):
            a = (i-1)*.86
            x, y = 67+29*sin(a), 78-36*cos(a)
            d.line((67, 103, x, y), TEAL, 4)
            petals(d, x, y, 18, PINK if i!=1 else SUN, .52*i)
        d.polygon(((48, 94), (70, 99), (87, 90), (85, 106), (65, 101), (48, 111)), SEA)
    else:
        for x, y, colour in ((78, 51, "#A1B146"), (51, 78, "#D43832"), (84, 84, "#FFA322")):
            d.ellipse((x-18, y-19, x+18, y+19), colour)
            d.line((x, y-16, x-6, y-29), OAK, 3)
            d.ellipse((x, y-26, x+16, y-18), TEAL)
            d.arc((x-11, y-13, x+11, y+11), 202, 254, CREAM, 3)
    lettering(d, (237, 49), "LINDENHOLM", 33, TEAL, 230, "bold")
    d.line((135, 72, 338, 72), HONEY, 2)
    lettering(d, (237, 92), "AUS DER GÄRTNEREI" if flowers else "VON DER INSEL", 18, TEAL, 234)
    return image


@cache
def ticket(index, flowers):
    image = Image.new("RGB", (188, 93), INK)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((4, 4, 183, 88), 6, outline=CREAM, width=2)
    name, price = (BOUQUETS if flowers else PRODUCE)[index][:2]
    lettering(d, (94, 26), name, 28, WHITE, 165, "italic")
    lettering(d, (94, 63), price+" €"+("" if flowers else " / kg"), 27, GOLD, 166)
    return image
