"""Striped barrel awning with a scalloped, piped valance."""

from math import cos, pi, sin

import greenware as gw

from model import BRASS, CREAM, GOLD, NAVY, RED


def awning(m):
    m.solid("markise", (0, -.62, .45), (4.11, 1.24, .51))
    m.disc(NAVY, (0, -.031, .677), .061, 4.104, axis="x")
    m.disc(BRASS, (0, -1.226, .215), .036, 4.137, "detail", axis="x")
    for x in (-1.936, 1.936):
        m.tube(NAVY, [(x, 0, .08), (x, -1.232, .21), (x, 0, .669)], .021, "detail")
    curve = [(-1.24 * sin(t * pi / 14), .194 + .51 * cos(t * pi / 14)) for t in range(8)]
    for i in range(-6, 7):
        x = i * .316
        colour = RED if i % 2 == 0 else CREAM
        points = [(x + dx, y, z) for y, z in curve for dx in (-.158, .158)]
        faces = [(j, j + 2, j + 3) for j in range(0, 14, 2)] + [(j, j + 3, j + 1) for j in range(0, 14, 2)]
        m.add(colour, gw.mesh(points, faces, two_sided=True), group="detail")
        hem = [(x + .158 * cos(j * pi / 10), -1.246, .154 - .154 * sin(j * pi / 10))
               for j in range(11)]
        rim = [(x + .158, -1.246, .222)] + hem + [(x - .158, -1.246, .222)]
        m.add(colour, gw.mesh(rim, [(0, j + 1, j) for j in range(1, 12)], two_sided=True), group="detail")
        m.tube(GOLD, hem, .008, "fine", sides=4)
        m.box(colour, (x, -.62, .45), (.316, 1.34, .037), "far", turn=(22.4, 0, 0))
        m.box(colour, (x, -1.23, .102), (.316, .034, .21), "far")
