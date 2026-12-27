"""A small freestanding seed rack with one illustrated sheet behind the retaining rails."""

from math import cos, sin, tau

from PIL import Image, ImageDraw

from examples.baudi.hof.druck import ASH, CREAM, DARK, GOLD, LEAF, LIME, MINT, OAK, PETROL, text
from examples.baudi.hof.plakate import daisy


def packet(d, x, y, name, colour):
    d.rounded_rectangle((x-76, y-101, x+76, y+101), radius=6, fill=CREAM)
    d.rectangle((x-69, y-94, x+69, y+34), fill=MINT)
    d.rounded_rectangle((x-16, y-95, x+16, y-88), radius=4, fill=DARK)
    if name in ("Möhre", "Radieschen", "Tomate"):
        if name == "Möhre":
            d.polygon([(x-36, y-63), (x+32, y-58), (x-22, y+31)], fill=colour)
        else:
            d.ellipse((x-45, y-61, x+45, y+23), fill=colour)
            d.ellipse((x-30, y-40, x-18, y-23), fill="#FFB995")
        for i in (-1, 0, 1):
            d.polygon([(x, y-46), (x+i*39-14, y-68), (x+i*41, y-81), (x+i*39+12, y-69)], fill=LEAF)
    elif name == "Basilikum":
        for i in range(6):
            a = i*tau/6
            points = [(x+u*cos(a)-v*sin(a), y-22+u*sin(a)+v*cos(a))
                      for u, v in ((0, 0), (31, -15), (54, 0), (35, 18))]
            d.polygon(points, fill=LEAF if i % 2 else LIME)
    else:
        daisy(d, x, y-23, 49, colour)
    text(d, (x, y+57), name, 25, DARK, 137, compact=True)


def print_board():
    image = Image.new("RGB", (768, 928), PETROL)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 767, 150), fill=DARK)
    text(d, (242, 75), "SAATGUT", 95, CREAM, 441, compact=True)
    d.rounded_rectangle((495, 26, 739, 124), radius=12, fill=GOLD)
    text(d, (617, 76), "ab 1,29 €", 47, DARK, 212, compact=True)
    products = (("Möhre", "#FB8732"), ("Basilikum", LEAF), ("Zinnie", "#EC5377"),
                ("Radieschen", "#DC304C"), ("Tomate", "#E74A35"), ("Sonnenblume", GOLD))
    for i in range(12):
        packet(d, 111+(i % 4)*182, 288+(i//4)*244, *products[i % 6])
    return image


def saatgut(m):
    m.box(OAK, (0, 0, 1.137), (1.186, .129, 1.421), .014)
    m.panel(print_board, (0, -.079, 1.137), 1.11, 1.341)
    m.solid("regal", (0, 0, .937), (1.178, .409, 1.874))
    for s in (-1, 1):
        m.box(PETROL, (s*.537, 0, .269), (.079, .118, .533))
        m.box(DARK, (s*.537, 0, .049), (.127, .481, .098), .016)
    if m.near:
        m.box(GOLD, (0, 0, 1.865), (1.218, .227, .065), .012)
        for i in range(3):
            m.box(ASH, (0, -.083, .487+i*.353), (1.157, .169, .035))
    if m.fine:
        for s in (-1, 1):
            m.box(ASH, (s*.576, -.07, 1.135), (.038, .103, 1.421))
        for i in range(3):
            m.box(GOLD, (0, -.133, .554+i*.353), (1.163, .042, .027))
            for j in range(4):
                m.disc(DARK, ((j-1.5)*.263, -.104, .787+i*.353), .009, .082, "+y", 8)
