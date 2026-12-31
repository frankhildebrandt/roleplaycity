"""A pocket feeler gauge with five blades swung out of the worn enamel guard."""

from functools import lru_cache
from math import cos, pi, sin
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from examples.restaurant.model import Model
from examples.tontechnik.finishes import mount

from paint import BLACK, BRASS, GOLD, IRON, STEEL, ZINC, distressed, typeface

BLADES = (.15, .25, .40, .65, .80)


def engravings():
    """Keep the engraved thicknesses and brushed lines aligned along each blade."""
    image = Image.new("RGB", (240, 32*len(BLADES)), "#C3CCCA")
    draw = ImageDraw.Draw(image)
    rng = Random(23)
    for i, thickness in enumerate(BLADES):
        y = 16+i*32
        for _ in range(39):
            x, v = rng.randrange(230), y+rng.randint(-15, 15)
            draw.line((x, v, x+rng.randrange(8, 92), v), rng.choice((ZINC, "#D5D5CA")))
        typeface(image, f"{thickness:.2f}".replace(".", ","), (175, y), (49, 18), IRON)
    return distressed(image, 257, seed=217)


@lru_cache
def guard():
    image = Image.new("RGB", (300, 64), GOLD)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((2, 2, 297, 61), 28, outline=ZINC, width=5)
    draw.rounded_rectangle((56, 13, 234, 50), 18, outline=BRASS, width=3)
    typeface(image, "0,05 - 1,00 mm", (145, 32), (151, 20), BLACK)
    rng = Random(544)
    for _ in range(144):
        x = rng.randrange(5, 290)
        y = rng.choice((7, 57))+rng.randrange(-5, 6)
        draw.line((x, y, x+rng.randrange(1, 19), y+rng.randint(-4, 4)), rng.choice((STEEL, ZINC)))
    return distressed(image, 241, seed=85)


def outline(m, length, heel, tip):
    """Round both ends, tapering the measuring blades towards their tips."""
    n = (8, 4, 2)[m.lod]
    points = []
    for x, r, start in ((length, tip, -.5), (0, heel, .5)):
        for i in range(n+1):
            a = pi*(start+i/n)
            points.append((x+r*cos(a), r*sin(a)))
    return points


def blade(m, i, thickness, z):
    leaf = Model(m.lod)
    shape = gw.loft([outline(m, .098, .007, .005)], thickness/1000)
    strip = leaf.put(ZINC, shape)
    if m.near:
        leaf.top(strip, engravings)
        uv = leaf.parts[-1][1].uv0
        uv[:, 1] = (uv[:, 1]+i)/len(BLADES)
    mount(m, leaf, (0, 0, z), yaw=-32+16*i)


def gauge(m):
    """Sandwich the folded leaves and fan around the same rivet at the origin."""
    profile = outline(m, .096, .012, .012)
    if m.near:
        m.put(STEEL, gw.loft([profile], .0015, at=(-.096, 0, 0)))
        m.box(IRON, (-.056, 0, .005), (.092, .016, .007))
        m.disc(STEEL, (0, 0, .005), .005, .007, sides=12)
        cover = m.put(GOLD, gw.loft([profile], .0015, at=(-.096, 0, .0085)))
        m.top(cover, guard)
        m.disc(ZINC, (-.096, 0, .0105), .0045, .001, sides=12)
    else:
        m.put(GOLD, gw.loft([profile], .01, at=(-.096, 0, 0)))
    z = .0038
    for i, thickness in enumerate(BLADES):
        blade(m, i, thickness, z)
        z += thickness/1000
    m.disc(STEEL, (0, 0, .012), .008, .004, sides=24)
    if m.fine:
        m.disc(ZINC, (0, 0, .0145), .006, .001, sides=20)
        m.box(IRON, (0, 0, .0152), (.009, .0014, .0004), turn=(0, 0, 38))
        for side in (-1, 1):
            for i in range(4):
                m.box(ZINC, (-.056, side*.0081, .003+.0012*i), (.088, .0002, .00036))
