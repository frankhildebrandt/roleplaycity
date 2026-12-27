"""Tiled shower samples, two finishes, a handset, a hose and a rain head."""

from functools import lru_cache
from math import cos, sin, tau

from printshop import DARK, DEEP, GOLD, ICE, MINT, SILVER, STEEL, WHITE, canvas
from rack import stock


@lru_cache
def subway(light):
    image, d = canvas(144, 264, WHITE)
    for i in range(11):
        for j in range(-1, 4):
            x, y = 48 * j + 24 * (i % 2), i * 24
            base = ICE if light else DEEP
            tone = (MINT if light else STEEL) if (j + i) % 7 == 0 else base
            d.rounded_rectangle((x, y, x + 46, y + 22), 2, tone)
    return image


@lru_cache
def jets():
    image, d = canvas(120, 120, SILVER)
    for j in range(1, 5):
        for i in range(j * 6):
            a = tau * i / (j * 6)
            x, y = 60 + cos(a) * j * 12, 60 + sin(a) * j * 12
            d.ellipse((x - 2, y - 2, x + 2, y + 2), DARK)
    return image


def system(m, x, light):
    color = DARK if light else SILVER
    with m.frame((x, .25, 0)):
        m.box(WHITE, (0, .048, .389), (1.163, .096, .586), top=ICE)
        m.box(STEEL, (0, 1.089, .087), (1.145, 2.035, .096), front=subway(light))
        if m.lod == 2:
            m.box(color, (0, 1.323, .194), (.038, 1.416, .064))
            m.box(color, (0, 2.054, .33), (.298, .058, .427))
            return
        m.bar(color, (-.196, .784, .21), (.196, .784, .21), .044, 10)
        m.bar(color, (0, .789, .21), (0, 2.036, .21), .019)
        m.bar(color, (0, 2.022, .21), (0, 2.022, .489), .019)
        with m.frame((0, 1.992, .489), pitch=180):
            m.disc(color, (0, 0, 0), .153, .037, 18)
            m.disc(SILVER, (0, .019, 0), .139, .009, 18, top=jets())
        if m.lod:
            return
        m.disc(STEEL, (.369, .098, .309), .059, .009, 12, top=jets())
        for s in (-1, 1):
            m.bar(color, (.173 * s, .784, .21), (.173 * s, .784, .117), .032)
            m.bar(GOLD, (.172 * s, .784, .211), (.131 * s, .784, .211), .05, 10)
        m.bar(color, (0, 1.652, .129), (0, 1.652, .211), .03)
        m.bar(color, (.31, 1.19, .23), (.31, 1.465, .248), .022)
        m.bar(color, (.31, 1.242, .125), (.31, 1.242, .24), .039)
        with m.frame((.31, 1.482, .258), pitch=90):
            m.disc(color, (0, 0, 0), .078, .049, 12, top=jets())
        m.rail(STEEL, [(.075, .776, .21), (.075, .445, .243), (.108, .362, .298),
                       (.205, .332, .316), (.296, .377, .293), (.316, .515, .268), (.31, 1.19, .23)], .012, 6)


def samples(m, side):
    for i in range(2):
        system(m, (i - .5) * 1.201, (i + side) % 2 == 0)


def duschen(m):
    stock(m, "Duschen   /   Regensysteme", (.25,), samples, (("Duschsystem", "169,00"),))
