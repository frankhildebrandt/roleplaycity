"""Small repeatable colour maps for the pizza, dough board and herbs."""

from math import cos, sin, tau
from random import Random

from PIL import Image, ImageDraw

from palette import (BASIL, BRICK, BUTTER, COFFEE, CREAM, CRUST, GOLD, HONEY, LEAF,
                     LINEN, PEEL, RED, TOMATO, WINE)


def baked():
    """Project a blistered rim and the passata onto one continuous surface."""
    image = Image.new("RGB", (256, 256), CRUST)
    d = ImageDraw.Draw(image)
    rng = Random(82)
    for r, shade in ((125, GOLD), (122, BUTTER), (114, GOLD), (108, CRUST)):
        d.ellipse((128-r, 128-r, 128+r, 128+r), shade)
    for _ in range(260):
        a, radius = rng.uniform(0, tau), rng.uniform(107, 120)
        x, y = 128+radius*cos(a), 128+radius*sin(a)
        r = rng.choice((1, 1, 2, 3))
        d.ellipse((x-r, y-r, x+r, y+r), rng.choice((BRICK, HONEY, CRUST, COFFEE)))
    d.ellipse((24, 24, 232, 232), RED)
    for _ in range(1100):
        a, radius = rng.uniform(0, tau), 101*rng.random()**.5
        x, y = 128+radius*cos(a), 128+radius*sin(a)
        d.ellipse((x, y, x+4, y+3), rng.choice((TOMATO, BRICK, PEEL, WINE)))
    return image


def tomato():
    image = Image.new("RGB", (64, 64), TOMATO)
    d = ImageDraw.Draw(image)
    d.ellipse((2, 2, 61, 61), PEEL, outline=RED, width=3)
    for i in range(4):
        d.pieslice((10, 10, 53, 53), 90*i+7, 90*i+83, RED)
        for j in (1, 2, 3):
            a = tau*(4*i+j)/16
            x, y = 32+15*cos(a), 32+15*sin(a)
            d.ellipse((x-1, y-2, x+1, y+2), BUTTER)
    d.ellipse((25, 25, 38, 38), GOLD)
    return image


def floured():
    image = Image.new("RGB", (192, 128), HONEY)
    d = ImageDraw.Draw(image)
    rng = Random(39)
    for i in range(128):
        d.line((0, i, 191, i), rng.choice((HONEY, "#BF7F4B", "#D3955E")))
    for _ in range(2200):
        x, y = rng.randrange(192), rng.randrange(128)
        d.point((x, y), rng.choice((LINEN, CREAM, BUTTER)))
    return image


def veins():
    image = Image.new("RGB", (64, 32), BASIL)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 63, 15), "#34803C")
    for x in range(5, 58, 9):
        d.line([(x + 11, 0), (x, 16), (x + 11, 31)], LEAF)
    d.line((0, 16, 63, 16), "#92BA5A", 2)
    return image
