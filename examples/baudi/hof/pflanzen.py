"""Six rooted pots per tray. Leaf and flower colours survive the distant silhouettes."""

from functools import partial
from math import cos, sin, tau
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from examples.baudi.hof.druck import AMBER, CLAY, CREAM, DARK, GOLD, LEAF, LIME, PETROL, text

SOIL, STEM = "#614332", "#336C3E"
FLOWERS = {
    "Sonnenhut": ("3,95", ("#FFBF19", "#F5A421", "#FFE15D")),
    "Margeriten": ("2,49", (CREAM, "#FDF8EF", "#FFDFE5")),
    "Lavendel": ("4,95", ("#9463C3", "#BE95E6", "#7758AA")),
    "Petunien": ("2,95", ("#EC3F67", "#FF7293", "#FC5373")),
}


def price(name):
    image = Image.new("RGB", (380, 80), PETROL)
    d = ImageDraw.Draw(image)
    d.rectangle((237, 0, 379, 79), fill=GOLD)
    text(d, (119, 40), name, 41, CREAM, 213, compact=True)
    text(d, (308, 40), FLOWERS[name][0]+" €", 39, DARK, 126, compact=True)
    return image


def foliage(m, x, y, rng, narrow):
    count = 13 if m.fine else 6
    for i in range(count):
        a = i*2.4+x+y
        h = rng.uniform(.097, .226)
        r = rng.uniform(.105, .205)
        w = (.022 if narrow else .057) * (1 if m.fine else 1.43)
        points = [(0, 0, 0), (r*.61, -w, h*.86), (r, 0, h), (r*.61, w, h*.86),
                  (r*.59, 0, h*1.08)]
        faces = [(j, (j+1) % 4, 4) for j in range(4)]
        paint = ("#42847A", "#7DA789", "#378865") if narrow else (LIME, LEAF, STEM, "#78AB40")
        m.put(paint[i % len(paint)], gw.mesh(points, faces, two_sided=True, at=(x, y, .197),
                                              turn=(0, 0, a*360/tau)))


def blossom(m, name, centre, colour, yaw):
    """Cup the petals around a raised disc and tilt the open face towards the aisle."""
    pink = name == "Petunien"
    r = .126 if name == "Sonnenhut" else .087
    count = 6 if pink else (12 if name == "Margeriten" else 10)
    width = .56 if pink else .24
    points, faces = [], []
    for i in range(count):
        t = i*tau/count
        a = len(points)
        for u, v, h in ((.09, 0, 0), (.7, -width, .045), (1, -.08, .3 if pink else -.23),
                        (.8, width, .095)):
            points.append((r*(u*cos(t)-v*sin(t)), r*(u*sin(t)+v*cos(t)), r*h))
        faces.extend(((a, a+1, a+2), (a, a+2, a+3)))
    m.put(colour, gw.mesh(points, faces, two_sided=True, at=centre, turn=(39, 0, yaw)))
    middle = SOIL if name == "Sonnenhut" else (CREAM if pink else GOLD)
    d = r*(.19 if pink else .36)
    m.oval(middle, centre, (d, d, d*.72), turn=(39, 0, yaw), sides=6)


def plant(m, name, x, y, index):
    rng = Random(index+164)
    heights = Random(index+311)
    colours = FLOWERS[name][1]
    lavender = name == "Lavendel"
    tall = lavender or name == "Sonnenhut"
    pot = CLAY if index % 2 else "#D37A4B"
    m.lathe(pot, (x, y, .024), [(.095, 0), (.142, .179)], sides=12)
    if m.fine:
        m.disc(AMBER, (x, y, .184), .149, .037, sides=12)
        m.disc(SOIL, (x, y, .204), .13, .006, sides=12)
    if m.near:
        foliage(m, x, y, rng, lavender)
    if not m.fine:
        depth = .206 if tall else .132
        m.oval(LEAF, (x, y, .195+.69*depth), (.166, .173, depth), sides=6)
    count = {"Sonnenhut": 1, "Margeriten": 3, "Lavendel": 6, "Petunien": 3}[name]
    for i in range(count if m.fine else min(count, 2 if m.near else 1)):
        t = i*tau/count + index*.4
        r = .093 if count > 1 and m.near else .021
        h = (.61 if tall else .466) + heights.uniform(-.041, .055)
        centre = (x+r*cos(t), y+r*sin(t), h)
        if m.fine:
            m.rail(STEM, [(x, y, .202), centre], .006 if lavender else .011, sides=5)
        colour = colours[(index+i) % 3]
        if lavender and m.fine:
            m.lathe(colour, (centre[0], centre[1], h-.063),
                    [(.018, 0), (.034, .057), (.012, .139)], sides=6)
        elif m.fine:
            blossom(m, name, centre, colour, rng.uniform(-70, 70))
        else:
            w, d = ((.074, .197) if lavender else (.111, .117 if count == 1 else .089))
            m.oval(colour, (centre[0], centre[1], h-.075), (w, w, d), sides=6)


def tray(m, name):
    m.box(DARK, (0, 0, .018), (1.157, .882, .036))
    for j in range(6):
        plant(m, name, (j % 3 - 1)*.369, (j//3-.5)*.422, j)
    if m.near:
        for s in (-1, 1):
            m.box(PETROL, (0, s*.435, .059), (1.154, .026, .089))
            m.box(PETROL, (s*.565, 0, .059), (.026, .866, .089))
        m.box(DARK, (0, -.505, .094), (.769, .123, .17), .015)
        m.panel(partial(price, name), (0, -.57, .094), .731, .154)


def sonnenhut(m):
    tray(m, "Sonnenhut")


def margeriten(m):
    tray(m, "Margeriten")


def lavendel(m):
    tray(m, "Lavendel")


def petunien(m):
    tray(m, "Petunien")
