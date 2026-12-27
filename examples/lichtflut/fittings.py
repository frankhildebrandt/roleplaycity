"""A fluted reception counter, modular twin seat and a lit dressing station."""

from functools import lru_cache
from math import cos, pi, sin

import greenware as gw
from PIL import Image, ImageDraw

from finishes import ASH, CORAL, FOAM, HONEY, INK, LIGHT, LIME, METAL, OAK, PETROL, SEA, SUN, WALNUT, WHITE
from identity import sun, text


@lru_cache
def welcome():
    image = Image.new("RGB", (384, 120), PETROL)
    draw = ImageDraw.Draw(image)
    sun(draw, 59, 60, 39)
    text(draw, (237, 60), "EMPFANG", 49, WHITE, 1)
    return image


def counter(m):
    """Make semicircular ends from the same radius as the oak tambour."""
    def capsule(paint, radius, bottom, height):
        segments = m.sides(16)
        outline = []
        for side in (1, -1):
            for i in range(segments+1):
                a = pi*(i/segments-.5)
                outline.append((side*(.78+radius*cos(a)), side*radius*sin(a)))
        m.put(paint, gw.loft([outline], height, at=(0, 0, bottom), crease_deg=40))

    capsule(INK, .296, 0, .109)
    capsule(OAK, .346, .109, .83)
    capsule(LIGHT, .373, .939, .027)
    capsule(LIME, .402, .966, .074)
    m.solid("desk", (0, 0, .52), (2.31, .75, 1.04))
    m.framed(INK, (0, -.407, .584), (1.1, .076, .374), welcome, (1.062, .336), .01)
    if m.near:
        for i in range(21):
            m.box(ASH if i % 2 else HONEY, ((i-10)*.078, -.36, .525), (.045, .028, .82))
    if m.fine:
        for side in (-1, 1):
            for i in range(1, 13):
                a = pi*(i/13-.5)
                m.box(ASH, (side*(.78+.359*cos(a)), .359*sin(a), .525), (.027, .046, .824),
                      turn=(0, 0, side*a*180/pi))


def sofa(m):
    m.solid("bench", (0, 0, .444), (2.078, .884, .888))
    m.box(PETROL, (0, 0, .226), (2.073, .872, .236), .054)
    m.box(PETROL, (0, .331, .63), (2.065, .222, .572), .064)
    for side in (-1, 1):
        m.box(SEA, (.449*side, -.108, .411), (.885, .648, .134), .043)
        m.box(PETROL, (.968*side, -.098, .471), (.142, .684, .327), .045)
        m.box(WALNUT, (.864*side, 0, .054), (.073, .738, .108), .012)
        if m.near:
            m.box(SEA, (.443*side, .196, .706), (.876, .156, .442), .044, (-9, 0, 0))
            m.box(SUN if side < 0 else CORAL, (.784*side, .016, .666),
                  (.226, .151, .328), .055, (-12, 12*side, 0))
        if m.fine:
            m.box(HONEY, (.968*side, -.091, .637), (.111, .632, .018), .007)
            for x in (.249, .635):
                m.disc(PETROL, (x*side, .105, .671), .018, .035, "+y", 10)


def mirror(m):
    m.box(LIME, (0, 0, .756), (1.844, .664, .076), .016)
    m.solid("vanity", (0, 0, .397), (1.84, .664, .794))
    m.solid("mirror", (0, .255, 1.42), (1.721, .123, 1.25))
    for side in (-1, 1):
        x = .697*side
        m.box(PETROL, (x, 0, .359), (.385, .618, .718), .013)
        if m.near:
            for z in (.17, .392, .614):
                m.box(ASH, (x, -.326, z), (.367, .034, .201), .01)
                m.box(INK, (x, -.354, z+.04), (.104, .022, .027))
    m.box(ASH, (0, .25, 1.419), (1.721, .12, 1.25), .027)
    m.box(INK, (0, .175, 1.417), (1.438, .03, 1.014))
    m.box("#A0BFC3", (0, .157, 1.417), (1.402, .012, .978))
    if not m.near:
        return
    for side in (-1, 1):
        for i in range(5):
            m.oval(LIGHT, (.786*side, .162, 1.002+i*.209), (.048, .052, .048), sides=10)
        for i in range(3):
            m.oval(LIGHT, (side*(.119+i*.232), .162, 1.979), (.048, .052, .048), sides=10)
    for x, w in ((-.435, .104), (-.539, .035)):
        m.box(FOAM, (x, .147, 1.434), (w, .008, .702), turn=(0, 26, 0))
    m.disc(METAL, (.608, -.08, .863), .074, .138)
    m.box(INK, (-.485, -.145, .816), (.318, .17, .044), .009)
    if m.fine:
        for i, colour in enumerate((HONEY, CORAL, WALNUT, LIME)):
            x = .55+.039*i
            m.disc(INK, (x, -.08, .989), .011, .136+.016*i)
            m.oval(colour, (x, -.08, 1.082+.008*i), (.02, .02, .037), sides=8)
            m.disc(colour, (-.594+i*.073, -.141, .841), .031, .006, sides=12)
