"""Nullwelle. A disused gun pit with a plated barrel and an improvised radio studio."""

from functools import lru_cache

import numpy as np
from PIL import Image, ImageDraw

from dock import BONE, BRASS, EMBER, INK, IRON, RED, RUST, TAR, ZINC
from examples.gaengeviertel.surfaces import grain, tile
from examples.glow import sign
from paint import lettering, weather

CONCRETE, FORT, MOSS = "#969681", "#646958", "#5A6844"
OXIDE, WASH, LEAD = "#824532", "#B6B49C", "#343E3D"


@lru_cache
def concrete():
    rng = np.random.default_rng(116)
    y, x = np.indices((256, 384))
    chalk = grain(rng, x.shape, 32)
    streaks = grain(rng, (32, 384), 8).repeat(8, axis=0)
    damp = np.clip(.33*streaks + .2*chalk + (y/256)**4, 0, 1)
    tone = grain(rng, x.shape, 4)*5 + chalk*10 + rng.normal(0, 5, x.shape)
    tone[(y % 64 < 2) | (x % 128 < 2)] -= 24
    tone[((x+8) % 64-12)**2 + (y % 64-18)**2 < 7] -= 47
    return tile([158, 158, 140] + tone[..., None] - damp[..., None]*[62, 46, 39])


@lru_cache
def number():
    image = Image.new("RGB", (432, 256), FORT)
    d = ImageDraw.Draw(image)
    lettering(d, 216, 92, "B  03", 132, BONE, 3)
    lettering(d, 216, 206, "AUSSER DIENST", 41, BRASS, 2)
    d.line((27, 154, 403, 22), OXIDE, 14)
    return weather(image)


@lru_cache
def live():
    image = Image.new("RGB", (480, 108), "#C12427")
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((7, 7, 473, 101), 14, outline=BONE, width=3)
    lettering(d, 240, 54, "AUF SENDUNG", 55, BONE, 2)
    return image.quantize(32, method=Image.Quantize.MEDIANCUT)


@lru_cache
def poster():
    """A skull in headphones marks the crew's late-night show on the interview wall."""
    image = Image.new("RGB", (600, 320), INK)
    d = ImageDraw.Draw(image)
    d.rectangle((9, 9, 590, 311), outline=BRASS, width=4)
    d.arc((59, 67, 241, 238), 172, 368, BRASS, 13)
    for x in (61, 239):
        d.rounded_rectangle((x-17, 143, x+17, 212), 8, BRASS)
    d.ellipse((87, 94, 213, 213), BONE)
    d.rectangle((118, 179, 182, 232), BONE)
    for x in (124, 176):
        d.ellipse((x-19, 137, x+19, 176), INK)
    d.polygon(((150, 172), (139, 195), (161, 195)), INK)
    for x in (131, 150, 169):
        d.line((x, 212, x, 232), INK, 5)
    lettering(d, 416, 79, "NULLWELLE", 44)
    lettering(d, 416, 165, "91,8", 90, BRASS, 2)
    lettering(d, 416, 249, "MITTERNACHTSFUNK", 24)
    return weather(image)


def studio_light(m):
    m.board(sign(live), 1.778, .446)


def bunker(m):
    m.box("#847F70", (0, 4.65, -.067), (10.326, 9.81, .173))
    m.block("slab", FORT, (0, 4.5, 3.905), (11.94, 10.77, .974), .177)
    m.block("rear", CONCRETE, (0, 9.21, 1.715), (11.52, 1.151, 3.43))
    m.box(MOSS, (0, 4.5, 4.43), (11.352, 10.25, .143), .045)
    m.block("lintel", CONCRETE, (0, .59, 3.026), (3.711, 1.18, .801))
    for side in (-1, 1):
        m.block(f"wing{side}", CONCRETE, (side*3.804, .59, 1.71), (3.91, 1.18, 3.42))
        m.block(f"wall{side}", CONCRETE, (side*5.157, 4.91, 1.71), (1.206, 7.47, 3.42))
        m.box(FORT, (5.812*side, 4.78, .491), (.34, 9.994, 1.024))
        m.box(LEAD, (side*3.852, -.047, 2.67), (3.373, .213, .432))
        if m.near:
            m.panel(concrete, (side*3.804, -.018, 1.712), 3.91, 3.41)
            m.panel(concrete, (side*5.777, 4.89, 1.726), 9.761, 3.41, (0, 0, side*90), (2.51, 1))
            m.panel(concrete, (side*4.535, 4.902, 1.72), 7.43, 3.391, (0, 0, -side*90), (2, 1))
            m.box(INK, (side*3.858, -.148, 2.67), (3.077, .043, .225))
            m.box(WASH, (side*3.849, -.239, 2.929), (3.479, .48, .118))
            m.box(LEAD, (side*1.846, -.038, 1.324), (.19, .23, 2.648))
            m.box(BRASS, (side*1.832, -.166, 1.301), (.139, .041, 2.578))
            if m.fine:
                for i in range(8):
                    m.box(IRON, (side*1.832, -.19, .207+i*.31), (.141, .016, .122))
                for i in range(4):
                    m.box(ZINC, (side*(2.49+.904*i), -.167, 2.675), (.062, .08, .231))
    if m.near:
        m.panel(number, (-3.81, -.038, 1.34), 2.574, 1.509)
        m.panel(poster, (-4.511, 3.228, 1.964), 2.055, 1.096, (0, 0, 90))
        m.panel(concrete, (0, 8.623, 1.71), 9.066, 3.372, tiles=(2.35, 1))
        m.box(FORT, (0, 8.56, .474), (9.115, .169, .958))
        for x in (2.76, 3.4, 4.04, 4.68):
            m.box(IRON, (x, -.087, 1.281), (.603, .13, 1.405))
            for z in (.919, 1.17, 1.421, 1.672):
                m.box(LEAD, (x, -.152, z), (.456, .113, .097), turn=(19, 0, 0))
        for x in (-2.82, 2.82):
            m.box(IRON, (x, 4.91, 3.311), (.162, 7.44, .213))
        for y in (1.51, 4.74, 8.16):
            m.box(IRON, (0, y, 3.213), (9.102, .172, .191))
    if m.fine:
        m.rail(RUST, [(3.776, 5.44, 4.861), (3.776, -.982, 4.596), (3.776, -1.011, 3.254),
                      (3.776, -.21, 3.168), (1.699, -.21, 3.191), (1.699, -.2, 2.583),
                      (1.699, 8.538, 2.589), (1.699, 8.538, .632)], .047, .117)
        for x in (-4.65, -1.72, 1.31, 4.39):
            m.box(RUST, (x, -.892, 3.912), (.32, .03, .216))
            m.disc(IRON, (x, -.947, 3.912), .069, .124, "+y", 8)


def gun_pit(m):
    """The cut-off breech and rusted gun tube are part of the abandoned emplacement."""
    widths = (2.26, 4.52, 5.94, 7.38, 8.19)
    for i, width in enumerate(widths):
        m.solid(f"plinth{i}", (0, 0, 1.304), (width, widths[-1-i], 2.607))
    m.disc(FORT, (0, 0, 1.083), 4.033, 2.224, sides=32)
    m.disc(CONCRETE, (0, 0, 2.399), 4.145, .48, sides=32)
    m.disc(LEAD, (0, 0, 2.694), 3.424, .169, sides=32)
    m.disc(OXIDE, (0, 0, 3.064), 2.372, .626, sides=26)
    m.box(IRON, (.17, .031, 3.848), (3.457, 2.891, 1.317), .19)
    m.solid("turret", (.17, .031, 3.513), (3.5, 2.901, 1.9))
    m.disc(FORT, (0, 0, 4.574), 2.369, .26, sides=22)
    m.disc(IRON, (-4.562, 0, 3.975), .238, 6.482, "+x", 16)
    m.solid("barrel", (-4.562, 0, 3.975), (6.482, .512, .512))
    m.disc(RUST, (-7.68, 0, 3.975), .31, .49, "+x", 16)
    if m.near:
        m.disc(OXIDE, (-2.499, 0, 3.975), .46, 2.501, "+x", 16)
        m.disc(TAR, (-7.94, 0, 3.975), .223, .11, "+x", 16)
        for x in (-3.92, -6.68):
            m.disc(LEAD, (x, 0, 3.975), .317, .16, "+x", 16)
        for x in (-1.007, .191, 1.389):
            m.box(OXIDE, (x, -1.429, 3.827), (.115, .129, 1.34))
        m.disc(FORT, (0, 0, .339), 4.151, .701, sides=32)
        m.box(INK, (.27, -1.408, 3.991), (2.611, .117, .185))
        m.disc(IRON, (.415, 0, 4.81), .723, .24, sides=18)
    if m.fine:
        for i in range(5):
            m.box(ZINC, (.42, -4.121, .405+i*.468), (.98, .51, .083))


def transmitter(m):
    """The lower truss tapers into red and cream sections above the tree line."""
    m.solid("base", (0, 0, .37), (2.431, 2.431, .74))
    m.box(FORT, (0, 0, .332), (2.561, 2.561, .666))
    posts = ((-1, -1), (1, -1), (0, 1))
    for i in range(7):
        colour = RED if i % 2 == 0 else BONE
        z, width = .665+2.615*i, 1.107-.125*i
        for j, (a, b) in enumerate(posts):
            u, v = posts[(j+1) % 3]
            base = (a*width, b*width, z)
            top = (u*(width-.125), v*(width-.125), z+2.615)
            m.beam(colour, base, (a*(width-.125), b*(width-.125), z+2.615), .123)
            if m.near or i < 4:
                m.beam(colour, base, top, .084)
            if m.near:
                m.beam(colour, base, (u*width, v*width, z), .073)
            if m.fine:
                m.beam(colour, (u*width, v*width, z), (a*(width-.125), b*(width-.125), z+2.615), .039)
    m.disc(IRON, (0, 0, 19.125), .436, .309, sides=12)
    m.disc(BONE, (0, 0, 20.634), .084, 2.908, sides=10)
    m.disc(EMBER, (0, 0, 22.182), .208, .344, sides=10)
    for i in (0, 1):
        z = 13.97+i*3.39
        m.box(ZINC, (0, 0, z), (5.26, .132, .131))
        for side in (-1, 1):
            m.box(RED, (2.525*side, 0, z), (.124, .112, 2.25))
            if m.near:
                m.box(BONE, (1.727*side, 0, z), (.061, 2.122, .078))
    if m.near:
        m.disc(LEAD, (-.751, -.735, 4.289), .344, .11, "+y", 16)
        m.lathe(BONE, (-.751, -.732, 4.289), [(0, 0), (.672, .132), (1.423, .793),
                (1.396, .848), (.676, .267), (0, .142)], 24, (61, 0, -24))
        m.beam(ZINC, (-.751, -.732, 4.289), (-1.358, -2.039, 5.113), .073)
        m.disc(RED, (-1.358, -2.039, 5.113), .177, .283, "+y", 12)
