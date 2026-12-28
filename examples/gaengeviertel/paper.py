"""Hand-drawn community notices, cards on green baize and paper plans for the back room."""

from functools import lru_cache
from math import sin, tau

from PIL import Image, ImageDraw

from signs import age, gull, plaque, text
from surfaces import (BEAM, BRASS, CREAM, HEMP, OAK, OXIDE, PETROL, SOAP, TAR,
                      WINE, ZINC)


@lru_cache
def board():
    sheet = Image.new("RGB", (432, 528), "#765338")
    d = ImageDraw.Draw(sheet)
    d.rectangle((19, 13, 409, 63), PETROL)
    text(d, (214, 39), "N E U E S   V O M   K A I", 24, CREAM, 1)
    d.rectangle((29, 79, 205, 303), CREAM)
    d.ellipse((48, 96, 188, 236), OXIDE)
    gull(d, 104, 151, .91, CREAM)
    gull(d, 154, 193, .55, PETROL)
    text(d, (116, 267), "HAFENKINO", 25, PETROL, 1)
    d.rectangle((217, 96, 386, 279), "#CFAC68")
    text(d, (300, 127), "FLOHMARKT", 22, WINE, 1)
    for i in range(5):
        d.line((237, 167+i*13, 343+i*5, 167+i*13), BEAM, 3)
    text(d, (298, 250), "SAMSTAG  8 - 13", 16, BEAM)
    d.rectangle((172, 284, 410, 493), "#21465B")
    text(d, (293, 323), "DEICHLAUF", 31, CREAM, 1)
    for j in range(3):
        d.line([(x, 367+j*17+10*sin(tau*x/87)) for x in range(195, 392)], BRASS, 6)
    text(d, (290, 457), "5  +  1 0   K M", 25, CREAM)
    d.rectangle((34, 327, 179, 455), SOAP)
    text(d, (106, 354), "ZU VERSCHENKEN", 13, PETROL, 1)
    for i in range(5):
        d.line((49, 377+i*9, 167-i*4, 377+i*9), ZINC, 3)
    for x in range(34, 179, 19):
        d.rectangle((x, 458, x+12, 489 if x % 2 else 506), CREAM)
    for x, y in ((121, 86), (302, 102), (275, 290), (108, 334)):
        d.ellipse((x-5, y-5, x+5, y+5), fill=WINE)
    return age(sheet, 2106)


@lru_cache
def routes():
    sheet = Image.new("RGB", (576, 384), PETROL)
    d = ImageDraw.Draw(sheet)
    d.rectangle((15, 13, 558, 368), "#D7BF91")
    for x in range(34, 552, 32):
        d.line((x, 48, x, 361), HEMP, 1)
    for y in range(58, 366, 34):
        d.line((20, y, 553, y), HEMP, 1)
    d.polygon([(15, 65), (104, 112), (161, 98), (264, 153), (300, 239), (263, 285),
               (355, 331), (480, 281), (529, 328), (558, 304), (558, 368), (15, 368)], ZINC)
    d.line([(57, 310), (162, 187), (235, 239), (421, 139), (508, 166)], WINE, 5)
    for x, y in ((57, 310), (162, 187), (235, 239), (421, 139), (508, 166)):
        d.ellipse((x-8, y-8, x+8, y+8), CREAM, outline=WINE, width=3)
    text(d, (390, 52), "LINDENHOLM  /  REEDE", 23, TAR, 1)
    text(d, (139, 333), "F Ä H R R I N N E", 15, CREAM)
    for x, y in ((335, 195), (46, 61), (437, 183)):
        d.rectangle((x, y, x+83, y+89), CREAM)
        d.rectangle((x+4, y+5, x+78, y+70), "#35525C")
        d.ellipse((x+38, y+7, x+65, y+34), BRASS)
        d.polygon([(x+7, y+54), (x+61, y+54), (x+54, y+64), (x+17, y+64)], SOAP)
        d.polygon([(x+18, y+48), (x+37, y+17), (x+37, y+48)], CREAM)
        d.ellipse((x+34, y-4, x+43, y+7), WINE)
    return age(sheet, 748)


def notices(m):
    plaque(m, board, 1.28, 1.565, OAK)


def chart(m):
    plaque(m, routes, 1.85, 1.24, BEAM)


def cards(m):
    """Three hands, a draw pile and the markers lie on the same portable tabletop felt."""
    base = m.box(PETROL, (0, 0, .003), (.822, .62, .006))
    m.top(base, cloth)
    for i, (x, y, angle) in enumerate(((-.264, .116, -7), (.017, -.191, 6), (.257, .113, 15))):
        for j in range(3 if m.near else 1):
            u, h = x+(j-1)*.041, .0076+.0031*j
            turn = (0, 0, angle+(j-1)*9)
            m.box(CREAM, (u, y, h), (.068, .101, .0028), turn=turn)
            if m.fine:
                m.disc(WINE if (i+j) % 2 else TAR, (u, y, h+.0022), .013, .0014, sides=8)
    m.box(WINE, (0, .088, .023), (.074, .105, .034))
    if m.near:
        for index, colour in enumerate((BRASS, ZINC, OXIDE)):
            for layer in range(index+2):
                m.disc(colour, (-.252+index*.054, -.082, .01+layer*.008), .023, .008, sides=12)


@lru_cache
def cloth():
    image = Image.new("RGB", (192, 144), "#1E5345")
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((4, 4, 187, 139), 12, outline=HEMP, width=2)
    gull(draw, 97, 74, .41, HEMP)
    return image
