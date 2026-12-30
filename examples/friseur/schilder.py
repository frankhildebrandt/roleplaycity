"""Enamel plates, raised brass, a striped cylinder and a glazed picture rail."""

from functools import partial
from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from examples.cladding import open_box
from examples.glow import sign
from material import BLUE, BRASS, BRONZE, DEEP, GOLD, OPAL, PEARL, RED, WALNUT
from schrift import fascia, label, seal, services
from wellen import panorama


def plate(m, image, w, h):
    """The mounting datum is the middle of the lower edge against the wall."""
    z = h/2
    window = (w-.068, h-.068)
    m.put(DEEP, open_box((w, .075, h), at=(0, -.0375, z), window=window))
    if m.near:
        m.trim(BRASS, (0, -.068, z), w-.008, h-.008, .028, .023)
    if m.fine:
        for x in (-w/2+.066, w/2-.066):
            for dz in (.042, h-.042):
                m.disc(BRONZE, (x, -.077, dz), .012, .012, "+y", 8)
    m.panel(image, (0, -.075, z), *window)


def schriftzug(m):
    plate(m, sign(fascia), 8.11, 1.109)
    if m.fine:
        for s in (-1, 1):
            m.box(GOLD, (4.063*s, -.042, .554), (.045, .081, 1.017))


def angebot(m):
    plate(m, services, .503, .8)


def personalschild(m):
    plate(m, partial(label, "PERSONAL"), 1.137, .306)


def wcschild(m):
    plate(m, partial(label, "WC"), 1.137, .306)
    if m.fine:
        for x in (-.38, .38):
            m.box(GOLD, (x, -.079, .153), (.042, .01, .042), .003, (0, 45, 0))


def wappen(m):
    m.disc(DEEP, (0, -.055, .633), .633, .11, "+y", 64)
    if m.near:
        m.disc(BRASS, (0, -.108, .633), .611, .025, "+y", 64)
    m.panel(seal, (0, .003, .633), 1.174, 1.174, (0, 0, 180), circle=True)
    m.panel(seal, (0, -.124, .633), 1.174, 1.174, circle=True)


def wandbild(m):
    m.box(WALNUT, (0, -.037, .861), (4.054, .074, 1.722), .015)
    if m.near:
        m.trim(BRASS, (0, -.076, .861), 3.994, 1.666, .026, .019)
    if m.fine:
        m.trim(GOLD, (0, -.087, .861), 3.923, 1.638, .009, .008)
    m.panel(panorama, (0, -.087, .861), 3.883, 1.618)


def stripes():
    """Tile a single full turn so the barber spiral meets at the rear seam."""
    image = Image.new("RGB", (256, 256), PEARL)
    d = ImageDraw.Draw(image)
    for i in range(-2, 2):
        for shift, colour in ((0, RED), (128, BLUE)):
            y = i*256+shift
            d.polygon([(0, y), (256, y+256), (256, y+320), (0, y+64)], colour)
    return image


def barrel(m, y):
    """Use a seam pair and cylindrical UVs instead of a texture projected on a box."""
    n = m.sides(32)
    points, uv, faces = [], [], []
    for i in range(n+1):
        a = i*tau/n
        for j in (0, 1):
            points.append((-.11*sin(a), y+.11*cos(a), .254+j*.986))
            uv.append((i/n, (1-j)*2.65))
        if i < n:
            k = 2*i
            faces += [(k, k+2, k+3), (k, k+3, k+1)]
    m.put(stripes, gw.mesh(points, faces, uv0=uv))


def saeule(m):
    y = -.134
    barrel(m, y)
    for z in (.183, 1.307):
        m.box(DEEP, (0, -.054, z), (.134, .108, .15), .012)
        m.disc(DEEP, (0, y, z), .13, .149, sides=32)
        if m.near:
            for dz in (-.063, .063):
                m.disc(BRASS, (0, y, z+dz), .133, .028, sides=32)
    m.lathe(BRONZE, (0, y, 0), [(.026, 0), (.07, .032), (.105, .092), (.124, .115)])
    if m.fine:
        for s in (-1, 1):
            m.disc(GOLD, (s*.109, y, .745), .008, 1.007, sides=8)
        m.disc(GOLD, (0, y, 1.387), .086, .022)
    m.oval(OPAL, (0, y, 1.459), (.115, .115, .126), sides=24)
