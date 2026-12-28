"""Twisted hemp rope, striped cork markers and painted numbers for the quayside."""

from functools import cache
from math import cos, sin, tau

import numpy as np
from PIL import Image, ImageDraw

from examples.mode.salon.forms import Display
from examples.tontechnik.finishes import front, mount
from .finishes import BRASS, CEDAR, CREAM, HONEY, INK, IRON, NAVY, WHITE, lettering


@cache
def hemp(turns=20):
    height = max(384, 9*turns)
    y, x = np.indices((height, 48))
    t = tau*(x/16-y*turns/height)
    strand = 14*np.cos(t) - 19*np.cos(t*2) - 9*np.cos(t*3) + 6*np.cos(7*t)
    rgb = np.array([202, 162, 107]) + strand.round()[..., None]
    return Image.fromarray(rgb.clip(0, 255).astype("uint8"))


@cache
def netting(baked=False):
    image = Image.new("RGB", (320, 236), "#152D2C")
    d = ImageDraw.Draw(image)
    for s in (-1, 1):
        for x in range(-240, 610, 16):
            d.line((x, 0, x+236*s, 236), "#447668", 3)
            d.line((x+1, 0, x+1+236*s, 236), "#9AA97B")
    for x in range(0, 324, 8):
        for y in range(x%16, 236, 16):
            d.ellipse((x-2, y-2, x+2, y+2), "#96A673")
    if baked:
        d.ellipse((88, 55, 232, 199), IRON, HONEY, 9)
        for i in range(18):
            a = tau*i/18
            d.line((160, 127, 160+62*cos(a), 127+62*sin(a)), "#81946B", 3)
        d.ellipse((118, 85, 202, 169), INK, "#9F7B4B", 5)
    return image


@cache
def stripes(colour):
    image = Image.new("RGB", (72, 128), colour)
    d = ImageDraw.Draw(image)
    for y, h, ink in ((41, 28, WHITE), (44, 3, NAVY), (91, 4, WHITE), (109, 19, NAVY)):
        d.rectangle((0, y, 71, y+h), ink)
    d.line((15, 5, 15, 113), "#FBDDAB", 2)
    return image


def buoy(m, at, paint, tilt, yaw=0):
    """Model the attachment eye as a rope loop passed through the top ferrule."""
    body = Display(m.lod)
    body.drape(stripes(paint), [(0, .04, .04), (.017, .068, .068), (.05, .081, .081),
                                (.121, .08, .08), (.18, .056, .056), (.208, .024, .024)], 18)
    body.disc(INK, (0, 0, .205), .026, .035, sides=12)
    if m.fine:
        body.rail(CREAM, [(-.013, 0, .216), (-.018, 0, .244), (0, 0, .255),
                          (.018, 0, .244), (.013, 0, .216)], .005, .006, sides=5)
    else:
        body.disc(CREAM, (0, 0, .231), .013, .043, sides=8)
    mount(m, body, at, tilt=tilt, yaw=yaw)


@cache
def stamp(mark):
    image = Image.new("RGB", (176, 54), NAVY)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((3, 3, 172, 50), 5, outline=CREAM, width=2)
    lettering(d, (88, 27), mark, 30, WHITE, 123)
    return image


def tag(m, at, mark):
    x, y, z = at
    plaque = m.box(CEDAR, at, (.163, .012, .052), .003)
    front(m, plaque, stamp(mark))
    if m.fine:
        for s in (-1, 1):
            m.disc(BRASS, (x+s*.069, y-.006, z), .003, .005, "+y", 6)


def ring(m, at, radius, thickness):
    x, y, z = at
    n = 24 if m.fine else 12
    path = [(x+radius*cos(tau*i/n), y, z+radius*sin(tau*i/n)) for i in range(n+1)]
    m.rail(hemp(), path, thickness, sides=6)
