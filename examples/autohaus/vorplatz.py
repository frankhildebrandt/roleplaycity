"""Modular paving, roadside directory and a planted pot of coastal grasses."""

from functools import lru_cache
from math import cos, sin, tau
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from grafik import CREAM, GOLD, INK, SEA, car, text
from oberflaechen import limestone


def pflaster(m):
    m.box("stone", (0, 0, -.021), (4, 4, .055))
    if m.lod == 2:
        return
    m.images["platten"] = limestone(outdoor=True)
    m.panel("platten", (0, 0, .009), 4, 4, turn=(-90, 0, 0))
    if m.lod == 0:
        for x in (-1.986, 1.986):
            m.panel("sand", (x, 0, .01), .028, 4, turn=(-90, 0, 0))


@lru_cache
def directions(reverse=False, ways=("Eingang", "Übergabe")):
    image = Image.new("RGB", (432, 864), INK)
    d = ImageDraw.Draw(image)
    d.ellipse((35, 38, 397, 400), fill=GOLD)
    for y in range(225, 412, 25):
        d.rectangle((15, y, 415, y+10), fill=INK)
    d.rectangle((0, 329, 432, 429), fill=INK)
    car(d, 216, 319, 1.085)
    text(d, 216, 419, "AUTOHAUS", 61, width=389)
    text(d, 216, 484, "L I N D E N H O L M", 29, GOLD, 383)
    for i, words in enumerate(ways):
        y = 618+i*152
        d.rectangle((0, y-74, 432, y+69), fill=SEA)
        side = 1-i if reverse else i
        text(d, 264-side*96, y, words, 47, CREAM, 289)
        x, s = (72, -1) if not side else (360, 1)
        d.line((x-36*s, y, x+29*s, y), fill=CREAM, width=13)
        d.line((x, y-36, x+36*s, y, x, y+36), fill=CREAM, width=13)
    return image


def stele(m, artwork=directions):
    m.slab("navy", (0, 0, .111), (1.384, .684, .222), .116)
    m.box("oak", (0, 0, .691), (.795, .253, 1.041))
    m.slab("petrol", (0, 0, 2.157), (1.222, 2.517, .327), .162, turn=(90, 0, 0))
    m.images["druck"] = artwork()
    m.panel("druck", (0, -.178, 2.147), 1.128, 2.256)
    m.solid("mast", (0, 0, 1.695), (1.228, .468, 3.39))
    if m.lod < 2:
        m.slab("gold", (0, 0, 2.157), (1.367, 2.588, .204), .175, turn=(90, 0, 0))
        m.box("gold", (0, 0, .284), (1.201, .53, .096))
        m.images["rueckseite"] = artwork(reverse=True)
        m.panel("rueckseite", (0, .178, 2.147), 1.128, 2.256, turn=(0, 0, 180))
    if not m.lod:
        for x in range(-4, 5):
            m.box("ash", (x*.082, -.14, .6), (.048, .052, .597), .006)
        for s in (-1, 1):
            m.box("navy", (s*.438, 0, .606), (.122, .318, .728), .027)


def kuebel(m):
    sides = 40 if not m.lod else 24
    m.lathe("petrol", (0, 0, 0), [(.269, 0), (.293, .066), (.341, .553),
                                 (.382, .64), (.352, .701)], sides=sides)
    m.solid("topf", (0, 0, .35), (.607, .607, .7))
    if m.lod < 2:
        m.disc("walnut", (0, 0, .697), .336, .019, sides=sides)
        m.disc("gold", (0, 0, .599), .368, .053, sides=sides)
    if not m.lod:
        m.disc("navy", (0, 0, .05), .309, .051, sides=sides)
        for i in range(20):
            x, y = cos(tau*i/20), sin(tau*i/20)
            m.rail("lagoon", [(.299*x, .299*y, .101), (.342*x, .342*y, .538)], .011, sides=6)


def blades():
    """Pack four leaf shades with a central rib and sun-bleached tips in one print."""
    image = Image.new("RGB", (128, 128))
    d = ImageDraw.Draw(image)
    for i, base in enumerate(((47, 105, 75), (94, 135, 62), (134, 154, 66), (87, 118, 52))):
        for y in range(128):
            for x in range(32):
                tone = 41*(1-y/127)**3 + (17 if x in (15, 16) else x%5-7) - y*.13
                d.point((32*i+x, y), tuple(round(c+tone) for c in base))
    return image


def strandhafer(m):
    rng = Random(21)
    if not m.lod:
        m.images["halme"] = blades()
    for i in range((78, 19, 7)[m.lod]):
        a = i*2.39996
        x, y = cos(a), sin(a)
        r = rng.uniform(.066, .312)
        h = 1.21 - 2.77*r + rng.uniform(-.135, .12)
        w = (.037, .081, .134)[m.lod]
        tip = (r*1.93*x, r*1.93*y, h)
        base = (r*.827*x, r*.827*y, 0)
        bend = (r*1.23*x, r*1.23*y, h*.815)
        if not m.lod:
            mid = (r*.94*x, r*.94*y, h*.48)
            points = [base, (mid[0]-w*y, mid[1]+w*x, mid[2]), (mid[0]+w*y, mid[1]-w*x, mid[2]),
                      (bend[0]-w*.72*y, bend[1]+w*.72*x, bend[2]),
                      (bend[0]+w*.72*y, bend[1]-w*.72*x, bend[2]), tip]
            u = (i%4+.5)/4
            uv = [(u, 1), (u-.11, .52), (u+.11, .52), (u-.11, .185), (u+.11, .185), (u, 0)]
            leaf = gw.mesh(points, [(0, 1, 2), (1, 3, 4), (1, 4, 2), (3, 5, 4)], uv0=uv, two_sided=True)
            m.add("halme", leaf)
        else:
            points = [base, (bend[0]-w*y, bend[1]+w*x, bend[2]), tip,
                      (bend[0]+w*y, bend[1]-w*x, bend[2]), (bend[0]+.043*x, bend[1]+.043*y, h*.578)]
            leaf = gw.mesh(points, [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4),
                                    (0, 3, 1), (3, 2, 1)], crease_deg=27)
            m.add(("leaf", "spruce", "lime", "reed", "leaf")[i % 5], leaf)
        if i % 7 == 0 and not m.lod:
            head = (r*1.715*x, r*1.715*y, h+.107)
            m.rail("reed", [base, head], .007, sides=6)
            m.add("gold", gw.ellipsoid(.017, .017, .08, rings=4, segments=8), head)
