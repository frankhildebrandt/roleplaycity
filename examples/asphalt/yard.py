"""Former paint slipway. The rear mural, practice wall and main gate face three different ways."""

from math import cos, sin, tau
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from examples.gaengeviertel.surfaces import quay
from examples.glow import lamp

from fixtures import slab, wall
from krake import mural
from paint import BONE, GOLD, INK, IRON, MINT, ORANGE, PINK, SEA, STEEL, TEAL, ZINC, concrete, distressed, typeface


def lettering():
    image = Image.new("RGB", (872, 233), INK)
    rng, draw = Random(175), ImageDraw.Draw(image)
    for i, colour in enumerate((ORANGE, PINK, SEA, GOLD)):
        for _ in range(120):
            x, y = rng.randint(-80, 267)+196*i, rng.randint(8, 226)
            draw.circle((x, y), rng.randint(2, 14), colour)
    draw.polygon([(49, 143), (121, 34), (843, 24), (794, 152)], INK)
    for x, y, colour in ((445, 96, PINK), (437, 85, MINT)):
        typeface(image, "SPRÜHWERFT", (x, y), (638, 116), colour, slant=45, stroke=5)
    draw.rectangle((214, 162, 654, 207), GOLD)
    typeface(image, "LEGALE WAND", (434, 184), (357, 33), INK, slant=11)
    return distressed(image, 975)


def practice():
    image = Image.new("RGB", (1056, 384), "#AAA79E")
    draw, rng = ImageDraw.Draw(image), Random(882)
    for x in range(0, 1056, 121):
        for y in range(0, 384, 111):
            draw.rectangle((x, y, x+121, y+111), outline="#767776")
    for x in range(43, 969, 56):
        draw.circle((x, rng.randrange(133, 216)), rng.randrange(111, 172), INK)
    for i, colour in enumerate((PINK, MINT, GOLD)):
        for _ in range(73):
            x, y = rng.randint(22, 370)+295*i, rng.randint(79, 321)
            r = rng.randint(3, 10)
            draw.circle((x, y), r, colour)
            if r >= 9:
                draw.line((x, y, x, y+rng.randint(10, 87)), colour, 4)
    for x, y, colour, weight in ((557, 211, SEA, 13), (545, 197, BONE, 11),
                                 (534, 186, INK, 10), (518, 175, PINK, 7), (515, 163, GOLD, 4)):
        typeface(image, "FREI", (x, y), (678, 210), colour, slant=132, stroke=weight)
    draw.polygon([(104, 344), (975, 227), (831, 283)], MINT)
    return distressed(image, 1786)


def gate(m):
    m.framed(INK, (0, 0, 3.74), (7.23, .216, 1.99), lettering, (7.11, 1.887), .032)
    for side in (-1, 1):
        x = side*3.23
        m.solid(f"post_{side}", (x, 0, 2.45), (.375, .371, 4.9))
        m.box(SEA, (x, 0, 2.45), (.299, .323, 4.9))
        m.box(IRON, (x, 0, .35), (.466, .482, .7))
        m.box(GOLD, (x, 0, 4.9), (.372, .41, .15))
        if m.near:
            for i, colour in enumerate((MINT, PINK, GOLD)):
                m.box(colour, (x, 0, .211+i*.168), (.477, .493, .072))
            m.box(IRON, (x*.57, -.312, 4.86), (.117, .917, .126))
            m.box(IRON, (x*.57, -.753, 4.81), (1.121, .294, .157))
            m.box(lamp("#FFDFBD"), (x*.57, -.742, 4.73), (.995, .223, .058))
    if m.fine:
        for i in range(-2, 3):
            m.box(ZINC, (1.617*i, .147, 3.727), (.092, .101, 2.088))


def spills(m):
    """Bake the paint drops as small fans, sharing the palette and batch with the steelwork."""
    rng = Random(53)
    for x, y, colour in ((-9.77, 11.42, PINK), (-9.49, 10.77, MINT), (-7.81, 17.94, ORANGE),
                         (-5.58, 18.06, GOLD), (4.8, 17.57, SEA), (8.64, 13.43, PINK)):
        for i in range(10 if m.fine else 1):
            u, v = x+rng.uniform(-.42, .42), y+rng.uniform(-.23, .23)
            r = rng.uniform(.037, .127) if i == 0 else rng.uniform(.012, .049)
            rim = [(u+cos(tau*j/7)*r, v+sin(tau*j/7)*r*.69, .004+i*.0002) for j in range(7)]
            m.put(colour, gw.mesh(rim, [(0, j, j+1) for j in range(1, 6)]))


def yard(m):
    slab(m, concrete, -13, 13, 0, 20)
    if m.near:
        spills(m)
    wall(m, "west", quay, (-11.55, 10.37, 1.58), (.413, 16.61, 3.16), True)
    wall(m, "east", concrete, (11.55, 10.37, 2.664), (.413, 16.61, 5.328), True)
    m.panel(practice, (11.32, 10.825, 2.673), 13.42, 4.879, (0, 0, -90))
    for side, h in ((-1, 3.16), (1, 5.328)):
        m.box(IRON, (side*11.55, 10.37, h+.073), (.572, 16.81, .146))
        for i, y in enumerate((2.1, 18.39)):
            x = side*11.55
            m.solid(f"pylon_{side}_{i}", (x, y, h/2), (.658, .689, h))
            m.box(IRON, (x, y, h/2), (.651, .683, h))
            m.box(SEA, (x, y, h+.051), (.733, .768, .198))
            if m.near:
                for z, colour in ((.75, PINK), (1, MINT), (1.25, GOLD)):
                    m.box(colour, (x, y, z), (.671, .704, .174))
    if m.fine:
        for y in (5, 9.5, 14):
            m.box(STEEL, (-11.271, y, 1.61), (.168, .174, 3.22))
            m.box(SEA, (-11.242, y, 2.741), (.232, .229, .174))


def painted_wall(m):
    wall(m, "rear", concrete, (0, 0, 2.97), (23.59, .48, 5.94))
    m.box(INK, (0, -.263, 2.987), (19.372, .056, 5.743))
    m.panel(mural, (0, -.295, 2.987), 19.2, 5.6)
    m.box(SEA, (0, 0, 5.992), (23.74, .706, .154))
    for side in (-1, 1):
        m.box(MINT, (side*9.788, -.292, 2.96), (.119, .099, 5.86))
        if m.near:
            for i in range(4):
                x = side*(1.34+i*2.802)
                m.box(IRON, (x, -.309, 6.145), (.089, 1.886, .089))
                m.box(IRON, (x, -1.223, 6.064), (1.219, .343, .204))
                m.box(lamp("#FFEFCA"), (x, -1.231, 5.953), (1.068, .256, .046))
        if m.fine:
            for i in range(3):
                x = (1.34+i*2.802)*side
                m.rail(STEEL, [(x, -.19, 6.172), (x+1.4*side, -.19, 6.082),
                               (x+2.802*side, -.19, 6.172)], .033, sides=6)
