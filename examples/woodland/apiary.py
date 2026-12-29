"""Wabengold. A farm shop and a separate, windowed extraction room under one steep roof."""

from functools import cache
from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from examples.gaengeviertel.surfaces import pantiles
from examples.inselleben.finishes import lettering
from examples.woodland.materials import (
    CREAM, GOLD, OAK, TEAL, ZINC, beam, panel, placard, planks, printwork,
)


def porch(m):
    """The striped sunshade covers the sale hatch without crossing the entrance."""
    if not m.near:
        m.box(GOLD, (-3.04, -.878, 2.793), (3.97, 1.94, .104), turn=(19, 0, 0))
        return
    for i in range(11):
        x, colour = -4.84+i*.36, GOLD if i%2 == 0 else CREAM
        m.box(colour, (x, -.873, 2.793), (.36, 1.94, .064), turn=(19, 0, 0))
        m.box(colour, (x, -1.79, 2.396), (.36, .061, .197))
        if m.fine:
            m.disc(colour, (x, -1.788, 2.31), .179, .059, "+y", 16)
    for x in (-4.94, -1.14):
        m.rail(TEAL, [(x, -.01, 2.03), (x, -1.75, 2.449)], .036)


def roof(m):
    tile = pantiles().convert("RGB")
    outline = [(-5.2, 3.27), (5.2, 3.27), (0, 6.85)]
    for y, indices in ((0, (0, 1, 2)), (7.5, (2, 1, 0))):
        m.put(planks("#E3AA44", True, 26), gw.mesh([(x, y, z) for x, z in outline],
              [indices], uv0=[(0, 0), (1, 0), (.5, 1)]))
    for side in (-1, 1):
        a, b = (side*5.826, 2.982), (0, 6.997)
        beam(m, tile, a, b, 3.75, 8.67, .242)
        beam(m, TEAL, a, b, -.618, .151, .316)
        m.box(TEAL, (side*5.76, 3.75, 2.903), (.205, 8.823, .183))
        if m.near:
            beam(m, CREAM, (side*5.54, 2.99), (0, 6.81), -.677, .114, .093)
            beam(m, TEAL, (side*2.85, 3.34), (side*2.85, 4.982), -.081, .126, .163)
            beam(m, TEAL, (side*2.85, 3.34), (side*1.25, 4.908), -.089, .138, .137)
    m.box(TEAL, (0, 3.75, 7.016), (.21, 8.762, .192))
    m.box(TEAL, (0, -.099, 3.257), (10.538, .239, .187))
    if m.near:
        for i in range(7):
            x = 1.339*(i-3)
            m.box(OAK, (x, 3.75, 3.196), (.127, 7.73, .197))
    if m.fine:
        for x in (-5.1, 5.1):
            m.rail(ZINC, [(x, -.261, .125), (x, -.261, 2.656),
                          (x*1.124, -.261, 2.844)], .057, .12)


@cache
def calendar():
    """Visitors can plan which combs to collect for the next harvest."""
    image = Image.new("RGB", (480, 268), CREAM)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 480, 63), TEAL)
    lettering(d, (240, 33), "Trachtkalender", 42, CREAM, 448)
    for i, plant in enumerate(("Obstblüte", "Raps", "Linde", "Heide")):
        y = 116+i*41
        d.line((10, y+20, 470, y+20), "#D8C79B", 2)
        lettering(d, (83, y), plant, 28, TEAL, 144)
        d.rounded_rectangle((167+i*63, y-13, 276+i*63, y+13), 7, GOLD)
    for i, month in enumerate(("APR", "MAI", "JUN", "JUL", "AUG")):
        lettering(d, (191+i*63, 83), month, 20, TEAL, 58)
    return image


def house(m):
    siding = planks("#E9B14F", count=16)
    m.box(planks("#C28852", count=27), (0, 3.75, .012), (10.4, 7.5, .024))
    panel(m, CREAM, (0, 3.75, 3.284), (10.4, 7.5, .134))
    panel(m, siding, (0, 7.41, 1.643), (10.4, .18, 3.286))
    panel(m, siding, (0, .09, 2.858), (10.4, .18, .844))
    for side in (-1, 1):
        for x, w in ((1.342, .507), (4.883, .634)):
            panel(m, siding, (side*x, .09, 1.221), (w, .18, 2.442))
        panel(m, siding, (side*3.082, .09, .465), (2.976, .18, .93))
        panel(m, siding, (side*5.106, 3.75, .51), (.188, 7.14, 1.02))
        panel(m, siding, (side*5.106, 3.75, 2.818), (.188, 7.14, .808))
        for y in (.373, 3.735, 7.108):
            panel(m, TEAL, (side*5.106, y, 1.723), (.208, .39, 1.452))
        m.box(TEAL, (side*1.144, -.017, 1.292), (.191, .264, 2.584))
        m.box(TEAL, (side*5.102, .017, 1.596), (.228, .276, 3.192))
        if m.near:
            for z in (.994, 2.16, 2.434):
                m.box(CREAM, (side*5.106, 3.75, z), (.251, 7.228, .081))
            for y in (1.43, 2.48, 4.87, 5.93):
                m.box(CREAM, (side*5.106, y, 1.72), (.107, .087, 1.412))
            for x in (1.58, 4.56):
                m.box(TEAL, (side*x, .046, 1.721), (.097, .267, 1.626))
    panel(m, OAK, (-3.066, -.047, .991), (3.371, 1.104, .122))
    m.box(TEAL, (3.08, .015, .948), (3.195, .514, .091))
    if m.near:
        placard(m, (-3.095, -.058, .504), (2.502, .115, .558),
                printwork("Honigverkauf", "HEUTE   •   SOMMERTRACHT", TEAL, CREAM), OAK)
        m.box(CREAM, (3.084, .081, 2.064), (2.961, .076, .071))
        for x in (2.55, 3.609):
            m.box(CREAM, (x, .081, 1.678), (.076, .076, 1.449))
        for x in (2.24, 3.91):
            m.box(TEAL, (x, -.183, .786), (1.39, .359, .268))
    for y in (1.312, 5.913):
        panel(m, planks("#EAD9BA"), (1.29, y, 1.615), (.159, 2.619, 3.23))
    panel(m, TEAL, (1.29, 3.62, 2.868), (.163, 2.198, .771))
    if m.near:
        placard(m, (-.38, 7.24, 1.724), (2.43, .14, 1.367), calendar(), OAK)
        with m.frame((1.17, 3.612, 2.768), -90):
            placard(m, (0, 0, 0), (1.803, .065, .396), printwork("SCHLEUDERRAUM", "", TEAL, CREAM))
    porch(m)
    roof(m)


@cache
def lettering_board():
    image = Image.new("RGB", (602, 164), TEAL)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((7, 7, 594, 156), 18, outline=GOLD, width=5)
    lettering(d, (301, 47), "I M K E R E I", 34, CREAM, 352)
    lettering(d, (301, 105), "Wabengold", 73, CREAM, 533, "bold")
    return image


def sign(m):
    placard(m, (0, 0, 0), (4.15, .175, 1.111), lettering_board(), OAK)
    for i in range(6):
        x, z = .635*cos(i*tau/6), 1.27+.635*sin(i*tau/6)
        m.disc(TEAL, (x, .053, z), .365, .094, "+y", 6)
        m.disc(GOLD if i%2 else "#FBC356", (x, -.014, z), .318, .092, "+y", 6)
    if m.near:
        m.oval("#402C18", (0, -.137, 1.254), (.374, .097, .214), sides=9)
        for side in (-1, 1):
            m.oval(CREAM, (side*.121, -.196, 1.496), (.123, .04, .172), (0, side*33, 0), 9)
            m.box(GOLD, (side*.089, -.211, 1.265), (.082, .055, .39))


models = {"wald_imkerei": house, "wald_wabengold": sign}
