"""Common case colours, machined faces and printed scales for the studio equipment."""

from dataclasses import replace
from functools import lru_cache
from math import cos, radians, sin

import numpy as np
from PIL import ImageFont

from examples.restaurant.model import take_face

RUBBER, BLACK, SLATE, BLUE = "#10151D", "#212933", "#394859", "#24485D"
STEEL, SILVER, IVORY = "#788C9E", "#CBD7DB", "#F8EBD1"
WALNUT, MAPLE, BRASS, GOLD = "#92452B", "#D98C52", "#C68536", "#FFC963"
PETROL, MINT, CYAN, CORAL = "#147777", "#73FFD3", "#5BCFF8", "#FF6349"


def mount(m, assembly, at, *, tilt=0, yaw=0):
    """Place a local assembly as one unit, keeping controls normal to its surface."""
    a, b = radians(tilt), radians(yaw)
    pitch = np.array(((1, 0, 0), (0, cos(a), -sin(a)), (0, sin(a), cos(a))))
    spin = np.array(((cos(b), -sin(b), 0), (sin(b), cos(b), 0), (0, 0, 1)))
    rotation = (spin @ pitch).T
    for paint, part in assembly.parts:
        m.parts.append((paint, replace(part, positions=part.positions @ rotation + at,
                                      normals=part.normals @ rotation)))


def front(m, part, artwork, *, rear=False):
    """Replace the flat front or rear cap, preserving the original bevel and silhouette."""
    sign = 1 if rear else -1
    indices = take_face(part, 1, sign)
    plane = part.positions[:, (0, 2)] * (-sign, 1)
    edge = plane[indices].reshape(-1, 2)
    uv = (plane - edge.min(axis=0)) / np.ptp(edge, axis=0)
    uv[:, 1] = 1 - uv[:, 1]
    m.parts.append((artwork, replace(part, indices=indices, uv0=uv)))


@lru_cache
def font(size):
    return ImageFont.load_default(size=size)


def label(draw, x, y, text, size, colour=IVORY):
    draw.text((x, y), text, font=font(size), fill=colour, anchor="mm")


def vu(draw, x, y, width, angle):
    """Paint a backlit moving-coil meter with a separate red overload arc."""
    r = width / 2
    draw.rounded_rectangle((x-r, y-.60*r, x+r, y+.60*r), r*.1, RUBBER)
    draw.rounded_rectangle((x-.92*r, y-.52*r, x+.92*r, y+.51*r), r*.08, "#FFDC92")
    pivot = y+.43*r
    for n in range(25):
        a = radians(-53 + n*4.4)
        colour = "#BA3423" if n >= 18 else BLACK
        length = .67 if n % 3 == 0 else .76
        draw.line((x+sin(a)*r*length, pivot-cos(a)*r*length,
                   x+sin(a)*r*.87, pivot-cos(a)*r*.87), colour, max(1, round(r*.023)))
    label(draw, x, y+.095*r, "VU", round(r*.26), BLACK)
    a = radians(angle)
    draw.line((x, pivot, x+sin(a)*r*.91, pivot-cos(a)*r*.91), "#CA3322", max(2, round(r*.036)))
    draw.ellipse((x-.14*r, pivot-.12*r, x+.14*r, pivot+.055*r), BLACK)


def meter(draw, x, bottom, width, steps, active, pitch=6):
    for i in range(steps):
        colour = CORAL if i >= steps*.88 else GOLD if i >= steps*.68 else MINT
        y = bottom - pitch*i
        draw.rectangle((x, y-pitch+2, x+width, y), colour if i < active else "#384554")
