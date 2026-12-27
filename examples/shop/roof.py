"""Pitched tile roof, boarded gables and rainwater goods."""

from math import atan, degrees, hypot

import greenware as gw

import surfaces
from examples.cladding import open_box
from model import BLUE, BRASS, CREAM, NAVY, RED, RUST, WHITE, WOOD


def gable(m, front):
    y = -.185 if front else 10.185
    profile = [(-5.8, 0, 3.68), (5.8, 0, 3.68), (0, 0, 5.84)]
    m.add("bohlen", gw.mesh(profile, [(0, 1, 2)], uv0=[(0, 1), (1, 1), (.5, 0)]),
          (0, y, 0), turn=(0, 0, 0 if front else 180))
    for side in (-1, 1):
        m.box(BLUE, (side * 1.982, y, 4.35), (.1, .085, 1.585), "detail", turn=(0, side * 45, 0))
        for x in (2.55, 4.35):
            h = 2.1 - x * .37
            m.box(WHITE, (side * x, y, 3.7 + h / 2), (.14, .16, h), "detail")
    m.box(NAVY, (0, y, 3.734), (11.7, .31, .116))
    m.box(CREAM, (0, y, 3.814), (11.46, .285, .05), "detail")


def roof(m):
    m.paint("bohlen", surfaces.boards())
    m.paint("pfannen", surfaces.shingles())
    gable(m, True)
    gable(m, False)
    width, rise = 6.14, 2.28
    slope, pitch = hypot(width, rise), degrees(atan(rise / width))
    for side in (-1, 1):
        centre = (side * width / 2, 5, 5.90 - rise / 2)
        turn = (0, side * pitch, 0)
        m.add(RUST, open_box((slope, 10.96, .18), "+z"), centre, turn=turn)
        x = side * slope / 2
        points = [(x, -5.48, .09), (x, 5.48, .09), (-x, 5.48, .09), (-x, -5.48, .09)]
        faces = [(0, 1, 2), (0, 2, 3)] if side == 1 else [(0, 2, 1), (0, 3, 2)]
        surface = gw.mesh(points, faces, uv0=[(0, 1), (1, 1), (1, 0), (0, 0)])
        m.add("pfannen", surface, centre, "detail", turn)
        m.add(RUST, surface, centre, "far", turn)
        for y in (-.48, 10.48):
            m.box(NAVY, (centre[0], y, centre[2] - .058), (slope + .04, .157, .259), turn=turn)
            m.box(CREAM, (centre[0], y, centre[2] + .009), (slope + .035, .175, .073),
                  "detail", turn=turn)
        m.disc(NAVY, (side * 6.14, 5, 3.58), .108, 11.07, "detail", "y")
        m.tube(BLUE, [(side * 5.903, 9.72, .07), (side * 5.903, 9.72, 3.2),
                      (side * 6.14, 9.72, 3.59)], .065, "detail", bend=.12)
        for z in (.3, 1.74, 3.12):
            m.disc(BRASS, (side * 5.903, 9.72, z), .079, .062, "fine")
        for i in range(13):
            m.box(WOOD, (side * 5.956, -.16 + i * .86, 3.535), (.4, .11, .13),
                  "fine", turn=(0, side * pitch, 0))
    m.disc(RED, (0, 5, 5.969), .124, 11.18, axis="y")
    for i in range(22):
        m.disc(RUST, (0, -.46 + i * .52, 5.969), .135, .032, "fine", "y")
