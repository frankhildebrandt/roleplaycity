"""Interior joinery, ribbed opal lighting and an oak reading lamp."""

from functools import cache
from math import cos, sin, tau

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

from finishes import ASH, BRASS, CHESTNUT, DARK, GLOW, GREEN, INK, MILK, OAK, SAGE, SAND, TEAL, WHITE
from plan import LEAF


@cache
def joinery():
    """Paint two recessed fields and an arched fan into a timber door."""
    image = Image.new("RGB", (192, 384), "#91AC9C")
    draw = ImageDraw.Draw(image)
    for margin, colour in ((0, TEAL), (4, SAGE), (9, GREEN), (12, "#81A492")):
        draw.rectangle((8+margin, 241+margin, 183-margin, 368-margin), colour)
        draw.rounded_rectangle((8+margin, 14+margin, 183-margin, 221-margin),
                               radius=82-margin, fill=colour)
        draw.rectangle((8+margin, 115, 183-margin, 221-margin), colour)
    for i in range(-2, 3):
        x = 96+24*i
        draw.line((x, 106, 96+i*31, 40+abs(i)*13), SAGE, 4)
    draw.line((26, 107, 166, 107), SAGE, 4)
    grain = np.random.default_rng(16).integers(-4, 5, (1, 192, 1))
    return Image.fromarray((np.array(image)+grain).astype("uint8"))


def door(m):
    """Rebate the visible leaf into both jambs without widening the clear passage."""
    at = (0, 0, 1.165)
    m.solid("blatt", at, (LEAF, .085, 2.33))
    m.framed(TEAL, at, (LEAF+.104, .085, 2.33), joinery, (1.084, 2.182), .009, both=True)
    if m.near:
        for side in (-1, 1):
            m.box(INK, (-.449, side*.05, 1.16), (.104, .015, .408))
            m.box(BRASS, (-.449, side*.064, 1.16), (.053, .016, .341), .006)
            if m.fine:
                m.box(DARK, (-.449, side*.074, 1.16), (.023, .008, .29))
                m.disc(BRASS, (-.449, side*.051, .883), .036, .017, "+y", 12)
                m.box(INK, (-.449, side*.061, .883), (.009, .004, .031))


def light(m):
    """The mounting cap sits at ceiling level, the luminous bowl hangs below it."""
    sides = 40 if m.fine else 16
    m.disc(TEAL, (0, 0, -.047), .232, .094, sides=sides)
    m.lathe(GLOW, (0, 0, 0), [(0, -.265), (.133, -.252), (.259, -.193),
                                (.304, -.114), (.296, -.083)], sides=sides)
    if m.near:
        m.disc(BRASS, (0, 0, -.093), .313, .031, sides=sides)
        m.disc(BRASS, (0, 0, -.271), .047, .026, sides=16 if m.fine else 8)
    if m.fine:
        for i in range(8):
            c, s = cos(tau*i/8), sin(tau*i/8)
            rim = [(.307, -.111), (.261, -.196), (.138, -.254)]
            points = [(c*r-s*v, s*r+c*v, z) for r, z in rim for v in (-.008, .008)]
            m.put(ASH, gw.mesh(points, [(0, 2, 1), (2, 3, 1), (2, 4, 3), (4, 5, 3)]))


def reading(m):
    sides = 48 if m.fine else 24
    m.disc(DARK, (0, 0, .03), .234, .06, sides=36 if m.fine else 20)
    m.disc(OAK, (0, 0, .772), .032, 1.434, sides=12)
    m.lathe(GLOW, (0, 0, 0), [(.316, 1.223), (.205, 1.681)], sides=sides)
    m.solid("lampe", (0, 0, .83), (.374, .374, 1.66))
    if m.near:
        for z, r in ((1.228, .318), (1.674, .212)):
            m.disc(CHESTNUT, (0, 0, z), r, .024, sides=sides)
        m.disc(BRASS, (0, 0, .139), .047, .167, sides=12)
    if m.fine:
        for i in range(12):
            c, s = cos(tau*i/12), sin(tau*i/12)
            m.rail(SAND, [(.317*c, .317*s, 1.233), (.21*c, .21*s, 1.666)], .006, sides=5)
        m.disc(BRASS, (0, 0, .062), .203, .009, sides=36)
        m.disc(BRASS, (.154, 0, 1.126), .004, .182, sides=6)
        m.oval(WHITE, (.154, 0, 1.031), (.019, .019, .023), sides=8)


def wardrobe(m):
    """Two linen doors, oak surround, a low drawer and a brass rail."""
    m.box(DARK, (0, 0, .067), (1.25, .519, .134))
    m.box(OAK, (0, 0, 1.145), (1.401, .567, 2.022), .016)
    m.box(ASH, (0, -.012, 2.189), (1.47, .633, .066), .009)
    m.solid("schrank", (0, -.013, 1.111), (1.404, .601, 2.222))
    if not m.near:
        return
    m.box(CHESTNUT, (0, -.304, .334), (1.311, .041, .313), .011)
    for side in (-1, 1):
        m.box(MILK, (side*.331, -.307, 1.317), (.632, .047, 1.566), .012)
        m.box(BRASS, (side*.055, -.354, 1.156), (.028, .047, .293), .009)
        if m.fine:
            m.box(SAND, (side*.332, -.335, 1.328), (.512, .009, 1.411))
            m.disc(BRASS, (side*.398, -.348, .336), .027, .054, "+y", 10)
