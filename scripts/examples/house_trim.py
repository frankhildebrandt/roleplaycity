"""Recessed windows, folding doors, shutters and flower boxes."""

from house_openings import FLANK, FRONT, HEIGHT, MIDDLE, place, ring
from house_palette import GLASS, GOLD, IVORY, LEAF, OAK, ROOF


def window(model, lod, center, wall, normal, width, side=False, inside=False):
    """Up close a frame and bars for the pane of the game, farther away a painted pane. The bars sit outside."""
    def layer(color, u, z, w, h, offset, depth):
        place(model, color, center + u, wall + normal * offset, z, w, depth, h, side)

    if lod == 2:
        layer(GLASS, 0, MIDDLE, width, HEIGHT, 0.044, 0.09)
        return
    if lod == 1:
        layer(IVORY, 0, MIDDLE, width + 0.21, 2.20, 0.025, 0.07)
        layer(GLASS, 0, MIDDLE, width, HEIGHT, 0.07, 0.06)
    else:
        ring(model, IVORY, center, wall - normal * 0.045, width, 0.21, side)
        layer(OAK, 0, 1.04, width + 0.33, 0.12, 0.132, 0.28)
        layer(OAK, 0, 3.28, width + 0.32, 0.11, 0.09, 0.20)
    if inside:
        return
    layer(IVORY, 0, MIDDLE, 0.077, 2.00, 0.121, 0.058)
    if lod == 0:
        layer(IVORY, 0, 2.61, width - 0.02, 0.067, 0.121, 0.058)
        for s in (-1, 1):
            layer(IVORY, s * width / 4, MIDDLE, 0.046, 2, 0.114, 0.05)


def flower_box(model, x):
    model.box(ROOF, x, -4.70, 0.92, 2.53, 0.43, 0.39)
    model.box(OAK, x, -4.70, 1.09, 2.61, 0.49, 0.087)
    for i in range(-4, 5):
        u = x + i * 0.268
        h = 1.34 + 0.085 * (i % 3)
        model.beam(LEAF, -4.75, (u, 1.08), (u - 0.16, h), 0.19, 0.108)
        model.beam(ROOF, -4.84, (u, 1.08), (u + 0.105, 1.32), 0.11, 0.074)
        model.disc(GOLD if i % 3 else IVORY, u - 0.13, -4.90, h - 0.025, 0.077, 0.086, 6)


def entrance(model, s, lod):
    x = s * 2.196
    box = model.box
    box(ROOF, x, -4.53, 1.375, 1.28, 0.13, 2.65)
    box(GLASS, x, -4.65, 1.86, 0.907, 0.05, 1.297)
    if lod == 1:
        return
    box(OAK, x, -4.61, 1.86, 1.016, 0.055, 1.416)
    box(IVORY, x, -4.69, 1.86, 0.047, 0.043, 1.29)
    box(IVORY, x, -4.69, 2.034, 0.91, 0.043, 0.045)
    for i in (-1, 1):
        box(OAK, x + i * 0.251, -4.61, 0.60, 0.43, 0.05, 0.81)
        box(ROOF, x + i * 0.251, -4.64, 0.60, 0.34, 0.05, 0.71)
    box(GOLD, x + s * 0.549, -4.65, 1.11, 0.060, 0.17, 0.29)
    box(OAK, x, -4.64, 3.34, 0.29, 0.54, 0.078)
    box(GOLD, x, -4.77, 3.11, 0.24, 0.24, 0.38)
    box(OAK, x, -4.77, 2.91, 0.29, 0.29, 0.067)


def trim(model, lod):
    for s in (-1, 1):
        for t in (-1, 1):
            window(model, lod, s * FRONT[0], t * 4.40, t, FRONT[1])
            window(model, lod, t * FLANK[0], s * 6.97, s, FLANK[1], side=True)
            if lod == 0:
                window(model, lod, s * FRONT[0], t * 4.10, -t, FRONT[1], inside=True)
                window(model, lod, t * FLANK[0], s * 6.67, -s, FLANK[1], side=True, inside=True)
                x = s * FRONT[0] + t * 1.62
                model.box(ROOF, x, -4.47, 2.15, 0.31, 0.14, 2.19)
                for i in range(-3, 4):
                    model.box(OAK, x, -4.548, 2.15 + i * 0.29, 0.317, 0.041, 0.036)
        if lod < 2:
            entrance(model, s, lod)
        if lod == 0:
            flower_box(model, s * FRONT[0])
