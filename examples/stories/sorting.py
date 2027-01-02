"""Covered recycling bays with open skips and a shared sorting point."""

from functools import partial
from math import sin
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from examples.glow import lamp
from examples.stories.salvage import OXIDE, PAINT, STEEL_PLATE
from examples.inselleben.finishes import lettering
from examples.stories.paint import BONE, GOLD, INK, OAK, ORANGE, RUST, SAND, SEA, STEEL, ZINC, plaque


def roofing():
    image = Image.new("RGB", (768, 48), STEEL)
    d = ImageDraw.Draw(image)
    for x in range(8, 768, 16):
        d.line((x, 0, x, 47), "#7D9095", 4)
    return image


def roof(m):
    m.box(STEEL, (0, 0, 6.048), (25.366, 9.176, .21), last=0)
    m.box(STEEL, (0, 0, 6.048), (25.366, 9.176, .21), top=roofing, first=1)
    m.box(SEA, (0, 4.12, 3.014), (24.705, .203, 6.028))
    m.solid("wand", (0, 4.12, 3.014), (24.705, .203, 6.028))
    m.solid("dach", (0, 0, 6.021), (25.366, 9.176, .312))
    for j in range(4):
        x = (j-1.5)*7.65
        for y in (-3.877, 3.976):
            m.box(INK, (x, y, 2.98), (.335, .358, 5.96))
            m.box(ORANGE, (x, y, .923), (.407, .424, 1.846))
            m.solid(f"pfosten{j}_{y}", (x, y, 2.98), (.409, .424, 5.96))
            for i in range(3):
                m.box(BONE, (x, y, .402+i*.543), (.414, .433, .255), last=1)
        m.box(INK, (x, 0, 5.792), (.335, 9.074, .312))
    for i in range(48):
        m.box(ZINC, (-12.22+i*.52, 0, 6.15), (.136, 9.155, .041), last=0)
        m.box(INK, (-12.22+i*.52, 4.005, 3.01), (.08, .08, 5.981), last=0)
    for x in (-7.65, 0, 7.65):
        m.box(lamp("#FFDEB2"), (x, -2.812, 5.88), (3.143, .365, .218), last=1)
        for s in (-1, 1):
            m.tube(GOLD, [(x+s*3.86, -3.88, 3.426), (x+s*2.08, -3.88, 5.739)], .104, 1)
    m.box(ORANGE, (0, -4.207, 5.48), (25.253, .328, 1.17))
    plaque(m, (0, -4.408, 5.539), 7.681, "SORTIERUNG", base=INK, depth=.487)
    for x in (-7.65, 7.65):
        for j in range(9):
            m.box(INK, (x+(j-4)*.852, -4.387, 5.486), (.298, .081, 1.074), turn=(0, 24, 0), last=1)
    m.solid("traeger", (0, -4.207, 5.48), (25.253, .328, 1.17))


def bin_body(m, paint, text):
    outline = [(-1.986, .04), (1.986, .04), (2.751, 1.952), (-2.751, 1.952)]
    m.box(INK, (0, 0, .738), (4.11, 2.887, 1.424))
    for side in (-1, 1):
        m.put(paint, gw.loft([outline], .157, axis="-y", at=(0, side*1.438+.077, 0)))
        m.box(INK, (0, side*1.45, 1.953), (5.698, .221, .138))
        m.box(paint, (side*2.379, 0, .993), (.182, 3.066, 2.093), turn=(0, side*21.82, 0))
        m.box(INK, (side*2.743, 0, 1.956), (.229, 3.196, .146))
        for x in (-1.9, -1.533, 1.533, 1.9):
            m.box(paint, (x, side*1.526, 1.012), (.114, .141, 1.846), last=1)
        for x in (-2.187, 2.187):
            m.disk(ZINC, (x, side*1.559, 1.538), .131, .34, "y", 12, 1)
            m.disk(INK, (x, side*1.733, 1.538), .168, .083, "y", 12, 0)
    plaque(m, (0, -1.579, 1.092), 2.68, text, base=INK, trim=GOLD)
    m.solid("mulde", (0, 0, 1.053), (5.18, 3.165, 2.106))


def skip(m, paint, text):
    bin_body(m, PAINT if text == "01   METALL" else paint, text)
    rng = Random(len(text))
    for i in range(21):
        x, y = (i % 7-3)*.614, (i//7-1)*.753
        z = 1.744+sin(i*4.793)*.235
        if text == "02   PAPPE":
            turn = (rng.randint(-14, 14), rng.randint(-16, 16), rng.randint(-19,19))
            m.box((OAK, SAND, "#C39058")[i % 3], (x, y, z), (.759, .904, .819), turn=turn)
            m.box(BONE, (x, y, z), (.762, .104, .834), turn=turn, last=0)
        elif text == "03   GLAS":
            m.lathe(("#488972", "#325F65", "#70A599", "#A9743E")[i % 4], (x, y, 1.4),
                    [(.197, 0), (.303, .079), (.303, .51), (.181, .646), (.149, z-.873)], sides=9, last=1)
            m.disk(ZINC, (x, y, z+.527), .171, .087, sides=9, last=1)
            if i % 2:
                m.box(SEA, (x, y, z-.117), (.731, .892, .938), first=2)
        else:
            tilt = (rng.randint(-27, 24), rng.randint(-36, 16), rng.randint(-47, 47))
            m.box((ZINC, STEEL_PLATE, OXIDE, INK)[i % 4], (x, y, z), (.748, .691, .875), turn=tilt)
            if i%3:
                m.disk(RUST, (x, y, z), .114, 1.067, "x", 12, 0)
            else:
                pipe = [(.128, -.42), (.161, -.42), (.161, .59), (.128, .59), (.128, -.42)]
                m.put(OXIDE, gw.revolve(pipe, sides=14, at=(x, y, z), turn=tilt), last=1)


def bales(m):
    """Unmarked reclaimed cardboard on a 1.2 by 0.8 metre pallet."""
    for x in (-.514, 0, .514):
        m.box(OAK, (x, 0, .061), (.154, .79, .122))
    m.box(SAND, (0, 0, .128), (1.2, .8, .048))
    for i in range(6):
        finish = ("#A77A4F", "#B69873", SAND)[i % 3]
        m.box(finish, (0, 0, .239+i*.174), (1.131+.027*sin(i), .741+.031*sin(i*3), .172), last=1)
        for j in range(2):
            m.box(OAK, (0, 0, .183+i*.174+j*.084), (1.168, .779, .019), last=0)
    m.box("#AA845E", (0, 0, .674), (1.141, .77, 1.044), first=2)
    for x in (-.361, .361):
        m.box(SEA, (x, 0, .67), (.047, .791, 1.06), last=1)
        m.box(ZINC, (x, -.398, .592), (.071, .027, .112), last=0)
    m.solid("ballen", (0, 0, .6), (1.2, .8, 1.2))


def receipt():
    image = Image.new("RGB", (432, 280), "#F3ECD7")
    d = ImageDraw.Draw(image)
    lettering(d, (216, 37), "SCHROTTKLIPPE", 41, INK, 391)
    lettering(d, (216, 91), "WIEGESCHEIN   /   0349", 30, SEA, 379)
    for y in (138, 187, 249):
        d.line((27, y, 401, y), STEEL, 2)
    d.line((289, 138, 289, 249), STEEL, 2)
    return image


def tickets(m):
    m.box(BONE, (0, 0, .041), (.379, .238, .082), .006)
    m.box(ORANGE, (0, 0, .017), (.388, .248, .021), last=1)
    m.box(BONE, (0, 0, .084), (.374, .235, .006), top=receipt, last=1)
    m.disk(INK, (0, -.081, .097), .011, .241, "x", 9, 0)


assets = {
    "story_sortierdach": roof, "story_wiegescheine": tickets,
    "story_altpapier": bales,
    "story_metall": partial(skip, paint=ORANGE, text="01   METALL"),
    "story_metall_en": partial(skip, paint=PAINT, text="01   METAL"),
    "story_pappe": partial(skip, paint="#326996", text="02   PAPPE"),
    "story_glas": partial(skip, paint="#448961", text="03   GLAS"),
}
