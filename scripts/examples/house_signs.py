"""The Seehaus lettering and sailboat are built entirely from geometry."""

from house_palette import GOLD, IVORY, OAK, ROOF


def letters(model):
    strokes = {
        "S": ((1, 2, 0, 2, 0, 1, 1, 1, 1, 0, 0, 0),),
        "E": ((1, 2, 0, 2, 0, 0, 1, 0), (0, 1, 0.83, 1)),
        "H": ((0, 0, 0, 2), (1, 0, 1, 2), (0, 1, 1, 1)),
        "A": ((0, 0, 0.5, 2, 1, 0), (0.18, 0.74, 0.82, 0.74)),
        "U": ((0, 2, 0, 0, 1, 0, 1, 2),),
    }
    for i, letter in enumerate("SEEHAUS"):
        x = (i - 3) * 0.398 - 0.118
        for path in strokes[letter]:
            points = [(x + u * 0.236, 3.122 + v * 0.182) for u, v in zip(path[::2], path[1::2])]
            for a, b in zip(points, points[1:]):
                if a[0] == b[0] or a[1] == b[1]:
                    model.box(IVORY, (a[0] + b[0]) / 2, -5.452, (a[1] + b[1]) / 2,
                              abs(a[0] - b[0]) + 0.05, 0.027, abs(a[1] - b[1]) + 0.05)
                else:
                    model.beam(IVORY, -5.452, a, b, 0.027, 0.050)


def sign(model, lod):
    if lod == 2:
        return
    for s in (-1, 1):
        model.box(OAK, s * 1.31, -5.33, 3.72, 0.067, 0.086, 0.32)
    model.box(GOLD, 0, -5.33, 3.30, 3.16, 0.136, 0.73)
    model.box(ROOF, 0, -5.394, 3.30, 3.055, 0.091, 0.63)
    model.disc(IVORY, 0, -4.68, 5.09, 0.966, 0.163, 16)
    model.disc(ROOF, 0, -4.79, 5.09, 0.884, 0.10, 16)
    model.prism(GOLD, -4.87, 0.077, [(-0.41, 4.59), (0.37, 4.59), (0.59, 4.81), (-0.56, 4.81)])
    model.prism(IVORY, -4.87, 0.067, [(-0.57, 4.914), (-0.064, 4.914), (-0.064, 5.721)])
    model.prism(IVORY, -4.87, 0.067, [(0.029, 4.914), (0.542, 4.914), (0.029, 5.43)])
    model.disc(GOLD, 0.447, -4.86, 5.513, 0.145, 0.056)
    letters(model)
