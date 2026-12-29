"""Exterior envelope and exposed timber structure, in metres."""

from house_openings import FLANK, FRONT, wall
from house_palette import CEDAR, IVORY, OAK, ROOF, STONE


def timbers(model, lod):
    """Only the close level has openings. Farther away painted panes cover the walls."""
    def pair(window):
        return [] if lod else [(s * window[0], window[1]) for s in (-1, 1)]

    wall(model, -6.67, 6.67, 4.25, pair(FRONT))
    for s in (-1, 1):
        ends = sorted((s * 1.42, s * 6.67))
        wall(model, *ends, -4.25, [w for w in pair(FRONT) if w[0] * s > 0])
        wall(model, -4.40, 4.40, s * 6.82, pair(FLANK), side=True)


def walls(model, lod):
    box = model.box
    box(STONE if lod < 2 else OAK, 0, -0.55, -0.29, 14.20, 10.1, 0.42)
    box(CEDAR, 0, -0.55, -0.03, 14.20, 10.1, 0.10)
    timbers(model, lod)
    box(CEDAR, 0, -4.25, 3.415, 2.84, 0.30, 1.27)
    for s in (-1, 1):
        model.prism(CEDAR, s * 4.25, 0.30, [(-6.97, 4.05), (6.97, 4.05), (0, 6.78)])
        if lod < 2:
            box(STONE, s * 4.045, -4.25, 0.44, 5.25, 0.43, 0.84)
            box(STONE, s * 6.82, 0, 0.44, 0.43, 8.94, 0.84)
            box(OAK, s * 1.45, -4.25, 1.39, 0.20, 0.49, 2.78)
            for t in (-1, 1):
                box(OAK, s * 6.78, t * 4.25, 2.40, 0.52, 0.45, 3.11)
    if lod < 2:
        box(STONE, 0, 4.25, 0.44, 13.34, 0.43, 0.84)
        box(OAK, 0, -4.25, 2.815, 3.13, 0.49, 0.21)


def truss(model, y):
    box = model.box
    box(OAK, 0, y, 3.92, 13.88, 0.24, 0.23)
    box(OAK, 0, y, 5.36, 0.21, 0.22, 2.76)
    for s in (-1, 1):
        model.beam(OAK, y, (0, 6.53), (s * 6.68, 3.93), 0.26, 0.18)
        model.beam(OAK, y, (s * 0.8, 3.98), (s * 3.32, 5.19), 0.19, 0.16)


def roof(model, lod):
    box = model.box
    box(ROOF, 0, 0, 6.89, 0.32, 11.88, 0.24)
    for s in (-1, 1):
        edge = s * 7.82
        model.beam(ROOF, 0, (0, 6.83), (edge, 3.80), 11.64, 0.19)
        box(OAK, s * 6.46, -5.33, 2.16, 0.26, 0.26, 4.28)
        if lod == 2:
            continue
        box(OAK, edge, 0, 3.71, 0.15, 11.74, 0.30)
        box(STONE, s * 6.46, -5.33, 0.43, 0.52, 0.52, 0.82)
        for t in (-1, 1):
            model.beam(OAK, t * 5.82, (0, 6.75), (edge, 3.72), 0.20, 0.29)
            if lod == 0:
                model.beam(IVORY, t * 5.923, (0, 6.78), (edge, 3.75), 0.027, 0.066)
        if lod == 0:
            model.beam(OAK, -5.33, (s * 6.46, 2.96), (s * 5.17, 3.93), 0.23, 0.21)
            for i in range(-9, 10):
                model.beam(ROOF, i * 0.59, (0, 6.953), (edge, 3.923), 0.048, 0.068)
    if lod < 2:
        box(OAK, 0, -5.33, 3.92, 13.49, 0.26, 0.27)
        for y in (-4.47, 4.47):
            truss(model, y)
    if lod == 0:
        for y in (-1.94, 1.68):
            truss(model, y)
        for s in (-1, 1):
            for i in range(-5, 6):
                model.beam(OAK, i * 1.065, (0, 6.61), (s * 7.73, 3.615), 0.14, 0.23)
        box(OAK, 0, 0, 6.50, 0.32, 11.65, 0.37)
