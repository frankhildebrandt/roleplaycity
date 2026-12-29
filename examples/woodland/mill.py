"""Balkenbruch. A drive-through mill under a raised ridge, with a working timber yard."""

from dataclasses import replace
from functools import cache
from math import cos, sin, tau

import numpy as np
from PIL import Image, ImageDraw

from examples.gaengeviertel.surfaces import grain, tile
from examples.restaurant.model import take_face
from examples.woodland.materials import (
    CEDAR, CREAM, END, GOLD, IRON, OAK, OXIDE, STEEL, TAR, TEAL, ZINC,
    beam, panel, placard, planks, printwork, weather,
)


def frame(m, y):
    """The king post and braces keep the full truck passage open underneath."""
    m.box(CEDAR, (0, y, 4.94), (14.5, .25, .31))
    for side in (-1, 1):
        beam(m, OAK, (0, 5), (side*4.8, 5.94), y, .21, .19)
        beam(m, CEDAR, (side*6.96, 3.32), (side*5.25, 4.86), y, .24, .24)
        m.box(OAK, (side*2.35, y, 6.05), (.22, .21, 2.19))
        if m.fine:
            m.box(IRON, (side*5.3, y, 4.92), (.22, .277, .385))
            m.box(IRON, (side*2.35, y, 6.52), (.28, .23, .28))
    m.box(OAK, (0, y, 6.39), (.2, .2, 2.74))


def hall(m):
    depth = 16
    walls, zinc = planks("#97533B", True, 18), weather("#416761", True)
    m.box(weather("#968575"), (0, 8, .012), (14.42, depth, .024))
    m.solid("roof", (0, 8, 5.18), (14.7, depth, .23))
    for side in (-1, 1):
        x = side*7.1
        panel(m, walls, (x, 8, .805), (.2, depth, 1.61))
        panel(m, walls, (x, 8, 4.46), (.2, depth, 1.48))
        if m.near:
            for z in (.22, 1.58, 3.69, 5.07):
                m.box(CEDAR, (x, 8, z), (.31, 16.06, .17))
            for y in range(1, 16):
                m.box(OAK, (x, y, 2.63), (.15, .12, 2.12))
            m.box(CREAM, (x, 8, 3.17), (.115, 16.014, .062))
        for y in (0, 4, 8, 12, 16):
            panel(m, CEDAR, (side*6.94, y, 2.6), (.42, .41, 5.2))
            if m.near:
                m.box(STEEL, (side*6.94, y, .31), (.49, .49, .62))
        for y in (0, 16):
            panel(m, walls, (side*5.15, y, 2.55), (3.74, .22, 5.1))
            if m.near:
                m.box(OAK, (side*3.35, y, 2.5), (.31, .46, 5.0))
                m.box(STEEL, (side*5.12, y, .18), (3.47, .36, .36))
                beam(m, OAK, (side*3.4, .45), (side*6.81, 3.81), y-.165, .11, .16)
        beam(m, zinc, (side*7.96, 5.07), (side*2.18, 6.61), 8, 17.86, .225)
        beam(m, zinc, (side*2.96, 7.07), (0, 7.89), 8, 17.82, .212)
        m.box(IRON, (side*7.91, 8, 5.01), (.14, 17.88, .22))
        m.box(OAK, (side*2.38, 8, 6.52), (.175, 16.42, .18))
        m.box(OAK, (side*2.38, 8, 7.05), (.175, 16.42, .16))
        if m.near:
            for y in (-.936, 16.936):
                beam(m, CREAM, (side*7.95, 5.07), (side*2.18, 6.61), y, .099, .25)
                beam(m, CREAM, (side*2.96, 7.07), (0, 7.89), y, .095, .23)
            for i in range(1, 13):
                m.box(STEEL, (side*2.38, i*1.25, 6.8), (.11, .08, .58))
        if m.fine:
            for y in range(18):
                beam(m, STEEL, (side*7.94, 5.19), (side*2.23, 6.712), y-.5, .045, .05)
                beam(m, STEEL, (side*2.94, 7.175), (0, 8.0), y-.5, .045, .047)
            m.box(GOLD, (side*1.75, 8, .028), (.092, 15.8, .006))
    for y in (0, 4, 8, 12, 16) if m.near else (0, 16):
        frame(m, y)
    if m.near:
        m.box(GOLD, (0, 8, 4.61), (.19, 16.6, .35))
        m.box(TAR, (0, 8, 4.415), (.31, 16.61, .056))
        m.box(OXIDE, (0, 3.68, 4.24), (.52, .77, .35), .035)
        m.disc(GOLD, (0, 3.68, 3.31), .154, .183, "+x")
        for y in (3.54, 3.82):
            m.rail(IRON, [(0, y, 3.31), (0, y, 4.19)], .019)
        m.rail(IRON, [(0, 3.68, 3.26), (0, 3.68, 3.06), (0, 3.54, 2.95),
                      (0, 3.41, 3), (0, 3.39, 3.11)], .034, .05)


def sign(m):
    placard(m, (0, 0, 0), (6.2, .16, 1.38),
            printwork("BALKENBRUCH", "SÄGEWERK  ·  HOLZ AB HOF", TEAL, CREAM), CEDAR)
    for x in (-2.44, 2.44):
        m.box(IRON, (x, .128, -.25), (.125, .162, 1.36))


def cyclone(m):
    """A tapered chip collector with a ring ladder and return duct to the west wall."""
    metal = "#92A5A2"
    m.solid("silo", (0, 0, 5.1), (2.79, 2.79, 10.2))
    m.lathe(metal, (0, 0, 0), [(0, .35), (.7, .35), (.72, 1.63), (1.58, 4.03),
                               (1.58, 9.84), (.57, 10.69), (.55, 11.46), (0, 11.46)], 24)
    m.rail(STEEL, [(0, 0, 8.96), (2.67, 0, 8.96), (4.49, 0, 5.95), (4.49, 0, 4.16)],
           .246, .44, 14)
    for side in (-1, 1):
        for y in (-1.04, 1.04):
            m.box(OXIDE, (side*1.02, y, 2.92), (.19, .19, 5.84))
            if m.near:
                beam(m, OXIDE, (side*1.02, .38), (-side*1.02, 2.84), y, .12, .13)
        if m.near:
            m.box(OXIDE, (side*.296, -1.69, 5.41), (.064, .064, 10.03))
    for z in (4.05, 8.82, 9.82):
        m.disc(OXIDE, (0, 0, z), 1.61, .19 if z != 8.82 else .6, sides=24)
    if m.near:
        for i in range(27):
            m.box(STEEL, (0, -1.69, .65+i*.37), (.59, .05, .047))
        for z in (5.16, 6.37, 7.58):
            m.disc(IRON, (0, 0, z), 1.596, .072, sides=24)
        if m.fine:
            for z in (4, 5.5, 7, 8.5, 10):
                arc = [(.37*cos(i*tau/20), -1.69-.46*sin(i*tau/20), z) for i in range(11)]
                m.rail(IRON, arc, .029, sides=6)


@cache
def rings():
    image = Image.new("RGB", (128, 128), END)
    d = ImageDraw.Draw(image)
    for r in range(6, 74, 5):
        d.ellipse((59-r, 67-r, 59+r, 67+r), outline="#BD8153", width=1)
    d.line([(63, 64), (89, 84), (92, 82), (118, 102)], CEDAR, 2)
    d.arc((10, 10, 118, 118), 227, 273, OXIDE, 4)
    d.ellipse((1, 1, 126, 126), outline="#6A4838", width=5)
    return image


@cache
def bark():
    rng = np.random.default_rng(42)
    strips = grain(rng, (128, 24), 2).repeat(8, axis=1)
    shade = strips*17 + grain(rng, strips.shape, 4)*8 + rng.normal(0, 5, strips.shape)
    return tile(np.array([111, 77, 56]) + shade[..., None]).convert("RGB")


def trunk(m, x, z, length, angle):
    """Map end grain directly on both cylinder caps, rotating the checks on neighbouring logs."""
    wood = m.disc(bark(), (x, 0, z), .276, length, "+y", 12)
    rotation = np.array(((cos(angle), -sin(angle)), (sin(angle), cos(angle))))
    uv = (wood.positions[:, (0, 2)] - (x, z)) @ rotation / .552 + .5
    for sign in (-1, 1):
        indices = take_face(wood, 1, sign)
        m.parts.append((rings(), replace(wood, indices=indices, uv0=uv.copy())))


def logs(m):
    m.solid("stack", (0, 0, .68), (2.29, 5.64, 1.36))
    m.solid("top", (0, 0, 1.53), (1.15, 5.64, .46))
    for y in (-2, 2):
        m.box(OAK, (0, y, .09), (2.77, .18, .18))
    for row in range(4):
        for i in range(4-row):
            k = 7*row+i
            x, z = (i-1.5+.5*row)*.548, .453+.475*row
            length = 5.58+.21*sin(k*2)
            trunk(m, x, z, length, k*2.39)
    if m.near:
        for side in (-1, 1):
            for y in (-2, 2):
                m.box(IRON, (side*1.196, y, .67), (.098, .21, 1.34))
                m.box(GOLD, (side*1.196, y, 1.27), (.103, .213, .089))


def saw(m):
    m.solid("track", (0, 0, .62), (1.29, 7.4, 1.24))
    m.solid("saw", (0, 0, 1.6), (1.87, .84, 3.2))
    for side in (-1, 1):
        m.box(TEAL, (side*.6, 0, .81), (.14, 7.4, .23))
        for y in (-3.54, 0, 3.54):
            m.box(IRON, (side*.58, y, .38), (.144, .17, .76))
        m.box(TEAL, (side*.803, 0, 1.56), (.248, .61, 3.12))
    m.box(GOLD, (0, 0, 3.04), (1.951, .78, .54), .06)
    m.box(STEEL, (0, 0, 2.25), (1.65, .31, .17))
    m.disc(ZINC, (.113, 0, 1.63), .61, .043, "+x", 36)
    m.disc(IRON, (.113, 0, 1.63), .11, .28, "+x", 12)
    m.disc(CEDAR, (0, -1.97, 1.27), .244, 3.24, "+y", 14)
    m.disc(END, (0, -3.598, 1.27), .226, .016, "+y", 14)
    if m.near:
        for i in range(17):
            m.disc(ZINC, (0, i*.444-3.552, .93), .102, 1.11, "+x", 10)
        m.box(TAR, (-.79, -.35, 1.54), (.38, .15, .58), .035)
        for i, colour in enumerate((GOLD, "#A3D155", "#FE522B")):
            m.disc(colour, (-.79, -.449, 1.38+.16*i), .058, .078, "+y", 10)
        if m.fine:
            for i in range(32):
                a = tau*i/32
                m.box(ZINC, (.113, .613*cos(a), 1.63+.613*sin(a)), (.041, .082, .084),
                      turn=(i*360/32+20, 0, 0))
            for i in range(10):
                m.box(IRON, (-.798+.177*i, -.397, 3.04), (.089, .018, .46), turn=(0, 18, 0))


models = {"wald_halle": hall, "wald_saegewerk": sign, "wald_abscheider": cyclone,
          "wald_rundholz": logs, "wald_gatter": saw}
