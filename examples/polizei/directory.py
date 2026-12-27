"""Numbered enamel room signs and orientation at both returns of the stair."""

from functools import lru_cache

from PIL import Image, ImageDraw

from printshop import GOLD, MINT, NAVY, SEA, SNOW, label, plaque
from signs import sign


def verhoer(m):
    sign(m, 1.81, .417, plaque("Verhörzimmer", "01"))


def umkleide(m):
    sign(m, 1.68, .396, plaque("Umkleide", "11"))


def waffenausgabe(m):
    sign(m, 2.081, .468, plaque("Waffenausgabe", "12"))


def pause(m):
    sign(m, 1.284, .323, plaque("WC", "13"))


def kaffeekueche(m):
    sign(m, 1.803, .409, plaque("Kaffeeküche", "14"))


def besprechung(m):
    sign(m, 1.809, .419, plaque("Besprechung", "21"))


def leitung(m):
    sign(m, 1.683, .393, plaque("Leitungsbüro", "22"))


@lru_cache
def storeys():
    image = Image.new("RGB", (780, 740), NAVY)
    d = ImageDraw.Draw(image)
    label(d, (390, 66), "AM LOTSENTOR", 74, GOLD)
    for i, (code, first, second) in enumerate((
        ("2", "Besprechung", "Leitungsbüro"),
        ("1", "Umkleide  /  Ausgabe", "WC  /  Kaffeeküche"),
        ("EG", "Empfang  /  Verhör", "Dienst  /  Gewahrsam"),
    )):
        y = 131 + i*201
        d.rectangle((17, y, 174, y+185), SEA)
        label(d, (95, y+91), code, 95, SNOW)
        label(d, (207, y+53), first, 52, SNOW, anchor="lm", width=543)
        label(d, (207, y+129), second, 47, MINT, anchor="lm", width=543)
        d.line((193, y+183, 754, y+183), SEA, 3)
    return image


def etagenplan(m):
    sign(m, 1.32, 1.246, storeys())


def personal(m):
    sign(m, 1.53, .375, plaque("Personal", "1"))


def fuehrung(m):
    sign(m, 1.53, .375, plaque("Leitung", "2"))
