"""Hand-painted wall motifs. The prints replace sections of plaster at all three LODs."""

from functools import lru_cache
from math import sin

from PIL import Image, ImageDraw

from finishes import BLUE, BLOOM, BRASS, GARDEN, GOLD, HARBOUR, INK, LEAF, PAPER, PINE, RED, SAGE, TIDE
from flash import Print, crescent, leaf, moth, poppy, star


def swallow(p):
    """Forked tail, swept wings and a red gorget against the setting sun."""
    p.dot(-6, -9, 49, GOLD)
    p.dot(-6, -9, 44, BLOOM)
    p.fill(INK, (-4, -4), (-49, -32), (-112, -47), (-82, -28), (-94, -26), (-66, -13),
           (-77, -11), (-49, 0), (-54, 4), (-10, 9))
    p.fill(TIDE, (-13, -2), (-49, -27), (-92, -41), (-52, -18), (-68, -21), (-32, -5))
    p.fill(INK, (-85, 40), (-29, 1), (-5, -12), (23, -10), (40, -24), (58, -22),
           (75, -12), (57, -12), (37, 6), (19, 16), (-23, 16), (-65, 53), (-44, 18))
    p.fill(PAPER, (-23, 10), (21, -2), (36, 4), (19, 13), (-21, 14), (-55, 39))
    p.fill(RED, (28, -7), (40, -17), (56, -15), (38, 1))
    p.dot(49, -18, 2, PAPER)
    p.fill(INK, (-28, 4), (-4, -36), (39, -76), (28, -50), (36, -58), (17, -25),
           (25, -31), (14, -9), (3, 0))
    p.fill(BLUE, (-22, -1), (-2, -33), (28, -62), (10, -31), (22, -38), (8, -16), (4, -7))
    p.line([(-14, -2), (5, -25), (19, -45)], TIDE, 2)
    for i in range(3):
        p.line([(x, 43+9*i+3*sin(.17*x+i)) for x in range(-23+9*i, 65-10*i)], TIDE, 3)
    for x, y, r in ((85, -38, 9), (76, 22, 6), (-53, -56, 6), (-96, 7, 9)):
        star(p, x, y, r)


def flourish(p):
    for side in (-1, 1):
        p.line([(0, 81), (41*side, 71), (83*side, 39), (101*side, -8)], PINE, 3)
        for x, y, a, b in ((42, 70, 38, 43), (56, 61, 93, 65), (78, 42, 73, 8),
                           (87, 30, 114, 20), (98, 1, 88, -27)):
            leaf(p, x*side, y, a*side, b, LEAF if y > 40 else SAGE)
        p.dot(102*side, -11, 6, RED)
        star(p, 69*side, -44, 9, BRASS)
        star(p, 82*side, -61, 4, BRASS)
    poppy(p)


@lru_cache
def studio_wall(design):
    image = Image.new("RGB", (720, 486), design.plaster)
    paint = swallow if design == HARBOUR else flourish
    paint(Print(ImageDraw.Draw(image), 360, 248, 238))
    return image


@lru_cache
def garden_wall():
    """Give each of the three bays a slightly different silhouette along the street."""
    image = Image.new("RGB", (1536, 512), GARDEN.plaster)
    draw = ImageDraw.Draw(image)
    for x, motif in ((273, moth), (768, flourish), (1263, crescent)):
        p = Print(draw, x, 279, 155)
        if motif != flourish:
            p.dot(0, 0, 103, BRASS)
            p.dot(0, 0, 101, PAPER)
        motif(p)
    return image
