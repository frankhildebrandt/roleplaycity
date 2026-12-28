"""Brick gables over the flats and a lower timber gallery between the two wings."""

from math import sqrt

import greenware as gw

from examples.cladding import open_box
from finishes import ASH, BRASS, GREEN, INK, IRON, MILK, SAND, TEAL, ZINC, brick
from plan import FLATS, HALL, HEIGHT

EAVES = HEIGHT + .17
PITCH = .62


def gable(m, x, y, half, side):
    """Continue the brick bond through the attic. The round louvre is a blind vent."""
    peak = EAVES+half*PITCH
    profile = [(x+side*half, y, EAVES), (x-side*half, y, EAVES), (x, y, peak)]
    uv = [(-side*u/2, -v) for u, _, v in profile]
    m.put(brick, gw.mesh(profile, [(0, 1, 2)], uv0=uv))
    height = EAVES + .42*half*PITCH
    m.disc(MILK, (x, y+side*.044, height), .57, .088, "+y", 24)
    m.disc(INK, (x, y+side*.098, height), .47, .043, "+y", 24)
    if m.near:
        for i in range(-3, 4):
            w = 2*sqrt(.455**2-(i*.113)**2)
            m.box(GREEN, (x, y+side*.145, height+i*.113), (w, .072, .057))
        m.box(SAND, (x, y+side*.056, EAVES+.045), (2*half-.32, .112, .09))
    if m.fine:
        m.box(MILK, (x, y+side*.187, height), (.049, .045, .92))
        for sign in (-1, 1):
            u = x+sign*half*.48
            m.box(IRON, (u, y+side*.027, EAVES+.55), (.052, .054, .49))
            m.box(IRON, (u, y+side*.062, EAVES+.55), (.264, .04, .048))


def slope(m, x, y0, y1, reach, height):
    """One trapezoidal half roof. The two planes meet on a single ridge line."""
    end = height - abs(reach)*PITCH
    left, right = sorted(((x, height), (x+reach, end)))
    points = [(u, y, z+h) for h in (0, .152) for y in (y0, y1) for u, z in (left, right)]
    faces = [(4, 5, 7, 6), (0, 2, 3, 1), (0, 1, 5, 4), (2, 6, 7, 3)]
    faces.append((0, 4, 6, 2) if reach < 0 else (1, 3, 7, 5))
    indices = [(a, b, c) for a, b, c, _ in faces] + [(a, c, d) for a, _, c, d in faces]
    m.put(IRON, gw.mesh(points, indices, crease_deg=32))
    for y, side in ((y0, -1), (y1, 1)):
        line = [(u, y+.014*side, z+h) for h in (-.123, .105) for u, z in (left, right)]
        indices = [(0, 1, 3), (0, 3, 2)] if side < 0 else [(0, 3, 1), (0, 2, 3)]
        m.put(MILK, gw.mesh(line, indices))
    if m.fine:
        length = y1-y0
        for i in range(1, round(length/.57)):
            u = y0 + length*i/round(length/.57)
            ridge = [(v, y, z+.166) for y in (u-.018, u+.018) for v, z in (left, right)]
            m.put(INK, gw.mesh(ridge, [(0, 1, 3), (0, 3, 2)]))


def roof(m, home):
    start, end = home.front, home.back
    half = (abs(home.edge)-HALL)/2
    x = home.side * (half+HALL)
    height = EAVES+half*PITCH
    for side in (-1, 1):
        gable(m, x, start if side < 0 else end, half, side)
        overhang = .345 if side == home.side else .013
        slope(m, x, start-.375, end+.375, side*(half+overhang), height)
    y = (start+end)/2
    m.box(INK, (x, y, height+.153), (.219, end-start+.847, .12))
    m.box(TEAL, (home.edge+home.side*.365, y, EAVES-.199), (.143, end-start+.779, .155))
    if m.near:
        for u in (start+.41, end-.41):
            pipe = home.edge+home.side*.098
            m.rail(ZINC, [(pipe, u, .005), (pipe, u, 2.785),
                          (home.edge+home.side*.36, u, 2.996)], .05, sides=8)
            if m.fine:
                for z in (.529, 2.313):
                    m.disc(IRON, (pipe, u, z), .062, .046, sides=10)
                    m.box(IRON, (home.edge+home.side*.039, u, z), (.078, .058, .042))
        m.box(IRON, (home.edge+home.side*.032, y, .151), (.064, end-start-.03, .302))
    chimney = x+home.side*.98
    m.box("#994E3A", (chimney, y+.86, height-.037), (.684, .748, 1.824))
    m.box(ZINC, (chimney, y+.86, height+.923), (.788, .849, .096))
    if m.near:
        for side in (-1, 1):
            m.disc(IRON, (chimney+side*.185, y+.86, height+1.106), .111, .27, sides=12)


def gallery(m):
    m.box(TEAL, (0, 11.9, 3.286), (4.132, 24.04, .152))
    for side in (-1, 1):
        x = side*1.927
        m.box(ASH, (x, 11.3, 2.941), (.207, 5.795, .198))
        for y in (9.04, 13.56):
            at, size = (x, y, 1.427), (.186, .186, 2.83)
            m.put(TEAL, open_box(size, "+z", "-z", at=at))
            m.solid(f"post_{side}_{y}", at, size)
            if m.near:
                m.box(INK, (x, y, .143), (.223, .223, .262))
                m.box(MILK, (x, y, 2.761), (.253, .253, .144))
                m.box(ASH, (x, y, 2.661), (.207, .207, .055))
    if m.near:
        for i in range(7):
            m.box(ASH, (0, 8.83+i*.821, 2.971), (3.64, .082, .138))


def portal(m):
    m.box(TEAL, (0, -.794, 2.891), (4.33, 1.588, .212))
    m.box(MILK, (0, -.816, 2.76), (4.127, 1.516, .05))
    for side in (-1, 1):
        x = side*1.879
        at, size = (x, -1.244, 1.365), (.194, .194, 2.73)
        m.put(TEAL, open_box(size, "-z", at=at))
        m.solid(f"entry_{side}", at, size)
        if m.near:
            m.box(INK, (x, -1.244, .139), (.254, .254, .278))
            m.box(MILK, (x, -1.244, 2.60), (.292, .292, .264))
            m.box(BRASS, (x, -1.244, 2.432), (.236, .236, .072))
            m.box(MILK, (side*1.993, -.042, 1.388), (.113, .084, 2.766))
    if m.fine:
        for i in range(9):
            m.box(ASH, ((i-4)*.391, -.804, 2.699), (.066, 1.431, .072))


def street(m):
    m.box(IRON, (0, 23.836, .153), (2*HALL, .072, .306))
    for home in FLATS:
        side, length, y = home.side, abs(home.edge)-HALL, home.front
        m.box(IRON, (side*(HALL+length/2), y-.036, .153), (length, .072, .306))
        m.box(IRON, (side*(HALL+length/2), home.back+.036, .153), (length, .072, .306))
        if not m.near:
            continue
        for offset in (5.856, abs(home.edge)-.493):
            x = side*offset
            m.box(TEAL, (x, y-.046, 1.694), (.598, .092, 1.809))
            for z in (1.025, 2.36):
                m.box(GREEN, (x, y-.11, z), (.538, .036, .124))
            if m.fine:
                for i in range(-2, 3):
                    m.panel(GREEN, (x+i*.105, y-.106, 1.696), .015, 1.774)
                for z in (1.065, 2.323):
                    m.box(INK, (x, y-.14, z), (.486, .025, .049))
