"""Visitor desk, reading corner, hearth and a framed landscape of Silbersee."""

from house_palette import CEDAR, GLASS, GOLD, IVORY, LEAF, OAK, ROOF, STONE


def lake(model):
    box = model.box
    box(OAK, 0, 4.00, 2.19, 4.84, 0.229, 2.53)
    box(IVORY, 0, 3.875, 2.19, 4.61, 0.04, 2.32)
    box(GLASS, 0, 3.844, 1.65, 4.38, 0.036, 0.99)
    model.disc(GOLD, 1.12, 3.844, 2.72, 0.401, 0.052, 20)
    model.prism(ROOF, 3.818, 0.045, [(-2.16, 2.03), (0.73, 2.03), (-0.787, 3.17)])
    model.prism(LEAF, 3.793, 0.04, [(-0.74, 2.02), (1.84, 2.02), (0.39, 2.86)])
    for i, x in enumerate((-1.87, -1.47, 1.94)):
        box(OAK, x, 3.76, 1.74, 0.067, 0.04, 0.63)
        for j in range(3):
            z = 1.65 + 0.29 * j
            width = 0.254 - j * 0.031
            model.prism(ROOF, 3.754 - j * 0.024, 0.027, [
                (x - width, z), (x + width, z), (x, z + 0.65 - (i % 2) * 0.15),
            ])
    for i in range(5):
        box(IVORY, 0.15 + i % 2 * 0.33, 3.796, 1.31 + i * 0.139, 0.5 + i * 0.28, 0.03, 0.026)


def desk(model):
    box = model.box
    box(CEDAR, -4.0, 0.10, 0.51, 3.66, 0.89, 0.98)
    box(OAK, -4.0, 0.10, 1.045, 3.88, 1.04, 0.126)
    box(ROOF, -4.0, -0.37, 0.54, 3.48, 0.094, 0.73)
    for i in range(-1, 2):
        box(GOLD, -4.0 + i * 0.97, -0.435, 0.54, 0.038, 0.04, 0.72)
    for i, color in enumerate((IVORY, ROOF, GOLD, IVORY)):
        box(color, -3.08, -0.01, 1.139 + i * 0.059, 0.43, 0.35, 0.059)
    box(OAK, -4.97, 0.03, 1.18, 0.38, 0.31, 0.15)
    box(IVORY, -4.97, 0.03, 1.47, 0.23, 0.23, 0.44)
    box(ROOF, -4.97, 0.03, 1.759, 0.49, 0.46, 0.15)


def furniture(model):
    box = model.box
    box(CEDAR, 3.25, 0.54, 0.807, 2.64, 1.18, 0.15)
    for s in (-1, 1):
        y = 0.54 + s * 1.064
        box(OAK, 3.25, y, 0.472, 2.55, 0.49, 0.127)
        for t in (-1, 1):
            box(OAK, 3.25 + 1.09 * t, 0.54 + s * 0.43, 0.40, 0.13, 0.13, 0.76)
            box(CEDAR, 3.25 + 1.02 * t, y, 0.227, 0.14, 0.41, 0.414)
    box(IVORY, 3.35, 0.6, 0.905, 0.92, 0.61, 0.045)
    box(ROOF, 3.35, 0.6, 0.934, 0.042, 0.61, 0.015)
    desk(model)
    lake(model)


def hearth(model, lod):
    if lod == 2:
        return
    box = model.box
    box(STONE, 5.86, 0, 3.66, 0.78, 0.78, 4.68)
    box(OAK, 5.86, 0, 6.031, 1.01, 1.01, 0.17)
    if lod == 0:
        box(STONE, 5.86, 0, 0.758, 1.22, 1.28, 1.476)
        box(OAK, 5.86, 0, 1.536, 1.34, 1.36, 0.152)
        box(OAK, 5.222, 0, 0.739, 0.13, 0.964, 1.02)
        for s in (-1, 1):
            box(GOLD, 5.14, s * 0.437, 0.74, 0.041, 0.075, 1.033)
            box(CEDAR, 5.12, 0, 0.427 + s * 0.065, 0.12, 0.64, 0.11)
