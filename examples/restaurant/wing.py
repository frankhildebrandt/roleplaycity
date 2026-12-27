"""West wing. Origin at the threshold to the dining room, office towards -Y."""

from math import atan2, degrees, hypot

import greenware as gw

from colour import CEDAR, CREAM, DENIM, GOLD, ICE, INK, MINT, NAVY, NUT, SEA, SURF
from examples.cladding import open_box
from surfaces import backsplash, brick, floorboards, galley_floor, standing_seams


def wall(m, name, at, size, colour=CREAM, omit=()):
    if m.near and omit:
        m.put(colour, open_box(size, *omit, at=at))
    else:
        m.box(colour, at, size)
    m.solid(name, at, size)


def roof(m):
    """Standing-seam lean-to with boxed eaves, draining away from the restaurant."""
    wall(m, "ceiling", (-1.85, 0, 3.39), (3.7, 9.2, 0.14))
    m.put(CREAM, gw.loft([[(-3.7, 3.44), (0, 3.44), (0, 3.9)]], 9.2, axis="-y", at=(0, 4.6, 0)))
    angle = -degrees(atan2(0.46, 3.7))
    slope = hypot(3.7, 0.46)
    run = slope + 0.4
    size, at = (run, 9.58, 0.125), (-1.92, 0, 3.717)
    if m.near:
        m.put(NAVY, open_box(size, "+z", at=at, turn=(0, angle, 0)))
        top = (at[0] - 0.46 * 0.0625 / slope, 0, at[2] + 3.7 * 0.0625 / slope)
        m.panel(standing_seams, top, run, 9.58, (-90, angle, 0), (3, 1))
        m.box(INK, (-3.945, 0, 3.437), (0.142, 9.56, 0.156))
        m.box(CREAM, (-3.756, 0, 3.296), (0.149, 9.43, 0.156))
        for side in (-1, 1):
            m.box(CREAM, (-1.92, side * 4.76, 3.685), (run, 0.113, 0.206), turn=(0, angle, 0))
        if m.fine:
            m.rail(INK, [(-3.78, 4.29, 0.19), (-3.78, 4.29, 3.13), (-3.938, 4.29, 3.42)],
                   0.061, bend=0.1)
            for z in (0.53, 2.92):
                m.disc(DENIM, (-3.78, 4.29, z), 0.074, 0.067, sides=10)
    else:
        m.box(NAVY, at, size, turn=(0, angle, 0))


def glazing(m, y, z, width, height):
    """Painted privacy panes, with a matching reveal on both sides of the masonry."""
    for side in (-1, 1):
        m.box(NAVY, (-1.75, y + side * 0.116, z), (width, 0.056, height))
        m.box(MINT, (-1.75, y + side * 0.151, z), (width - 0.172, 0.032, height - 0.19))
        for i in range(-1, 2):
            x = -1.75 + i * (width - 0.172) / 4
            m.box(CREAM, (x, y + side * 0.174, z), (0.044, 0.045, height - 0.184))
        m.box(CREAM, (-1.75, y + side * 0.172, z + height * 0.148), (width - 0.16, 0.054, 0.061))
        m.box(CEDAR, (-1.75, y + side * 0.173, z - height / 2), (width + 0.176, 0.25, 0.076))
        if m.fine:
            for i in range(4):
                x = -1.75 + (i - 1.5) * (width - 0.172) / 4
                m.box(ICE, (x, y + side * 0.17, z + height * 0.313),
                      ((width - 0.26) / 4 - 0.041, 0.009, height * 0.35 - 0.141))


def outside(m):
    m.panel(brick, (-3.7, 0, 1.66), 9.2, 3.32, (0, 0, -90), (9.2, 3.32))
    for side in (-1, 1):
        m.panel(brick, (-1.85, side * 4.6, 1.66), 3.7, 3.32, (0, 0, 90 + side * 90), (3.7, 3.32))
        for x in (-3.64, -0.085):
            m.box(CREAM, (x, side * 4.626, 1.654), (0.173, 0.12, 3.308))
    for z, h, finish in ((0.256, 0.512, NAVY), (0.549, 0.074, CREAM), (3.185, 0.103, NAVY)):
        m.box(finish, (-3.732, 0, z), (0.098, 9.27, h))
        for side in (-1, 1):
            m.box(finish, (-1.85, side * 4.66, z), (3.7, 0.12, h))
    glazing(m, -4.5, 1.923, 2.426, 1.757)
    glazing(m, 4.5, 2.662, 1.654, 0.643)
    for y in (-3.81, -0.752, 0.752, 2.468):
        for x, r, length, tint in ((-3.727, 0.377, 0.098, CREAM), (-3.792, 0.316, 0.058, NAVY),
                                   (-3.828, 0.263, 0.026, MINT)):
            m.disc(tint, (x, y, 2.46), r, length, "+x", 20)
        if m.fine:
            m.box(CREAM, (-3.849, y, 2.46), (0.036, 0.039, 0.534))
            m.box(CREAM, (-3.849, y, 2.46), (0.036, 0.534, 0.039))


def lining(m):
    m.panel(floorboards, (-1.75, -2.83, 0.01), 3.5, 3.14, (-90, 0, 0), (1.3, 2))
    m.panel(galley_floor, (-1.75, 2.83, 0.01), 3.5, 3.14, (-90, 0, 0), (3, 2.7))
    m.panel(galley_floor, (-1.75, 0, 0.01), 3.5, 2.52, (-90, 0, 0), (3, 2))
    for x, angle in ((-3.5, 90), (0, -90)):
        inset = 0.01 if x else -0.01
        m.panel(backsplash, (x + inset, 2.83, 0.83), 3.14, 1.64, (0, 0, angle), (2.8, 1.46))
        m.box(SEA, (x, 2.83, 1.666), (0.063, 3.14, 0.071))
        m.box(NAVY, (x, -2.83, 0.4615), (0.046, 3.14, 0.923))
        m.box(CEDAR, (x, -2.83, 0.958), (0.085, 3.14, 0.07))
    m.panel(backsplash, (-1.75, 4.392, 0.83), 3.5, 1.64, tiles=(3.1, 1.46))
    m.box(SEA, (-1.75, 4.39, 1.666), (3.437, 0.055, 0.071))
    m.box(NAVY, (-1.75, -4.391, 0.4615), (3.454, 0.038, 0.923))
    m.box(CEDAR, (-1.75, -4.385, 0.958), (3.415, 0.068, 0.07))
    m.box(SEA, (-3.49, 0, 0.568), (0.042, 2.04, 1.136))
    m.box(GOLD, (-3.478, 0, 1.143), (0.069, 2.04, 0.043))
    if m.fine:
        for y in (-4.362, -1.336, 1.336, 4.362):
            m.box(NUT, (-1.75, y, 3.253), (3.5, 0.076, 0.134))
        for y in (-3.52, -2.12):
            m.box(CEDAR, (-3.478, y, 0.48), (0.063, 0.046, 0.903))


def seitenfluegel(m):
    if m.near:
        m.put(NUT, open_box((3.5, 8.8, 0.108), "+z", at=(-1.75, 0, -0.044)))
    else:
        m.box(NUT, (-1.75, 0, -0.044), (3.5, 8.8, 0.108))
    wall(m, "west", (-3.6, 0, 1.66), (0.2, 9.2, 3.32), omit=("-x", "-y", "+y"))
    for y, name in ((-4.5, "front"), (4.5, "rear")):
        wall(m, name, (-1.75, y, 1.66), (3.5, 0.2, 3.32), SURF if y > 0 else CREAM,
             omit=("+y",) if y > 0 else ("-y",))
    roof(m)
    if m.near:
        outside(m)
        lining(m)
