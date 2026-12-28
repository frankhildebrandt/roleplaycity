"""A cast island letterbox with a rain hood, collection plate and winged envelope."""

from functools import cache

import greenware as gw
from PIL import Image, ImageDraw

from examples.tontechnik.finishes import front
from .finishes import BRASS, CREAM, INK, NAVY, RED, SILVER, lettering

SUN, SHADE, RIM = "#FFB827", "#DF841A", "#FFD66A"


@cache
def emblem():
    image = Image.new("RGB", (432, 394), SUN)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((7, 7, 424, 386), 20, outline=SHADE, width=5)
    d.rounded_rectangle((14, 14, 417, 379), 15, outline=RIM, width=3)
    for s in (-1, 1):
        for i in range(3):
            y = 52+23*i
            x = 216+s*(164-i*19)
            u = 216+s*69
            d.polygon(((x, y), (x-s*12, y+16), (u, y+33), (u, y+17)), NAVY)
    d.rounded_rectangle((150, 52, 282, 145), 8, CREAM, NAVY, 8)
    d.line(((153, 138), (205, 95), (226, 95), (278, 138)), NAVY, 6)
    d.polygon(((154, 57), (278, 57), (216, 111)), CREAM)
    d.line(((154, 57), (216, 111), (278, 57)), NAVY, 8)
    lettering(d, (216, 196), "Inselpost", 57, NAVY, 290, "bold")
    return image


@cache
def collection():
    image = Image.new("RGB", (334, 116), CREAM)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((4, 4, 329, 111), 9, outline=NAVY, width=3)
    lettering(d, (167, 27), "L E E R U N G", 24, NAVY, 287)
    d.line((27, 47, 307, 47), RED, 2)
    for i, (day, time) in enumerate((("Mo – Fr", "16 Uhr"), ("Sa", "11 Uhr"))):
        lettering(d, (94, 65+i*27), day, 24, INK, 117)
        lettering(d, (234, 65+i*27), time, 24, INK, 117)
    return image


def pedestal(m):
    if not m.near:
        m.box(NAVY, (0, 0, .404), (.131, .131, .808))
        return
    m.lathe(NAVY, (0, 0, 0), [(.142, 0), (.142, .037), (.124, .053), (.099, .061),
                              (.078, .097), (.066, .137), (.064, .209), (.053, .235),
                              (.053, .605), (.068, .636), (.072, .733), (.118, .765)])
    for z, r in ((.188, .071), (.656, .076)):
        m.disc(BRASS, (0, 0, z), r, .024, sides=24)
    if m.fine:
        for x in (-.084, .084):
            for y in (-.084, .084):
                m.disc(SILVER, (x, y, .045), .012, .027, sides=6)
        for side in (-1, 1):
            m.rail(NAVY, [(side*.033, 0, .555), (side*.159, 0, .762)], .013, sides=8)


def hood(m):
    steps = (10, 4, 2)[m.lod]
    edge = [(-.245, 1.361), (.245, 1.361)]
    for i in range(steps+1):
        t = 1-2*i/steps
        edge.append((t*.245, 1.46-.071*t*t))
    m.put(SUN, gw.loft([edge], .34, axis="-y", at=(0, .184, 0)))
    if m.near:
        m.box(SHADE, (0, .014, 1.363), (.486, .335, .024), .005)
        m.box(RIM, (0, -.144, 1.334), (.389, .078, .027), .007, (13, 0, 0))
        m.box(NAVY, (0, -.139, 1.291), (.376, .023, .079), .009)
        m.box(INK, (0, -.15, 1.292), (.339, .01, .045), .004)
        if m.fine:
            for x in (-.18, .18):
                m.box(SHADE, (x, -.153, 1.308), (.013, .053, .042), .003, (13, 0, 0))
                m.disc(BRASS, (x, -.151, 1.275), .004, .004, "+y", 8)
    else:
        m.box(NAVY, (0, -.138, 1.292), (.369, .021, .055))


def letterbox(m):
    m.solid("box", (0, .006, .72), (.451, .332, 1.44))
    pedestal(m)
    m.box(SUN, (0, .015, 1.074), (.441, .294, .608), .019)
    hood(m)
    door = m.box(SHADE, (0, -.133, 1.025), (.414, .024, .385), .011)
    front(m, door, emblem())
    if not m.near:
        return
    m.box(NAVY, (0, 0, .765), (.437, .299, .046), .009)
    m.box(SHADE, (0, .013, .797), (.462, .313, .04), .009)
    plate = m.box(NAVY, (0, -.147, .913), (.204, .012, .075), .004)
    front(m, plate, collection())
    for z in (.929, 1.11):
        m.disc(NAVY, (-.209, -.135, z), .012, .062, sides=12)
    m.disc(BRASS, (.154, -.146, .919), .021, .016, "+y", 16)
    if m.fine:
        m.disc(INK, (.154, -.155, .924), .006, .006, "+y", 8)
        m.box(INK, (.154, -.155, .915), (.006, .005, .012))
        for x in (-.093, .093):
            m.disc(BRASS, (x, -.154, .913), .004, .004, "+y", 6)
        for z in (.927, 1.045, 1.163):
            for x in (-.22, .22):
                m.box(RIM, (x, .013, z), (.012, .187, .027), .005)
        for i in range(4):
            m.box(SHADE, (0, .163, 1.011+i*.067), (.297, .019, .026), .008)
        for x in (-.183, .183):
            for z in (.852, 1.293):
                m.disc(BRASS, (x, .163, z), .008, .008, "+y", 6)
