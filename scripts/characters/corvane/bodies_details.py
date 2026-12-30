"""Seams, panels, openings and folds. Every factory returns a step that works on one drafted half of a body.

Fields are functions of the pattern values and return signed distances in millimetres."""

import numpy as np

from complexion import fade
from corvane.bodies_cloth import grid, lattice, within
from corvane.bodies_plan import behind
from underwear.panels import BAND, CLOTH, SKIN, STITCH


def seam(field, width=3, role=STITCH):
    """Lay a strip along the zero line of a field."""
    return lambda piece, block: piece.seam(field(piece.values), width, role)


def seams(field, offsets, width=3, role=STITCH):
    """Repeat a strip at several distances."""
    def step(piece, block):
        for offset in offsets:
            piece.seam(field(piece.values) - offset, width, role)
    return step


def inset(field, role=BAND):
    """Set in a panel of another material wherever the field is negative."""
    return lambda piece, block: piece.cut(field(piece.values), role)


def part(region, *steps):
    """Limit steps to the cloth where a region is negative."""
    return lambda piece, block: within(piece, region(piece.values), lambda: [step(piece, block) for step in steps])


def placket(low, high, width=24, *, role=BAND):
    """Face the centre front with a straight strip between two heights and stitch around it."""
    def step(piece, block):
        def box(half, v):
            return np.maximum.reduce((abs(v["mm"]) - half, low - v["h"], v["h"] - high)) + behind(v)
        piece.cut(box(width / 2, piece.values), role)
        piece.seam(box(width / 2 + 4, piece.values), 2)
    return step


def pocket(x, top, width, height, *, point=0):
    """Stitch a patch pocket with a faced upper edge onto the front."""
    def box(v):
        across = abs(v["mm"] - x) - width / 2
        floor = top - height - point * (1 - 2 * abs(v["mm"] - x) / width)
        return np.maximum.reduce((across, floor - v["h"], v["h"] - top)) + behind(v)

    def step(piece, block):
        lattice(piece, box(piece.values) - 8, 19)
        within(piece, box(piece.values), lambda: piece.cut(top - 13 - piece.values["h"], BAND))
        piece.seam(box(piece.values), 3)
    return step


def window(field, *, fine=0, width=5, role=BAND):
    """Open a hole where the field is negative and bind it. Fine is the grid laid around a small hole first."""
    def cut(piece, block):
        if fine:
            lattice(piece, field(piece.values) - width - 6, fine)
        piece.values["window"] = field(piece.values)
        piece.cut(piece.values["window"], SKIN)
        piece.binding(piece.values["window"], width, role)
    return cut


def bridges(region, bands, *, bind=5, role=BAND):
    """Open a region and span it with (field, width) bands that end in the surrounding cloth."""
    def step(piece, block):
        piece.values["region"] = region(piece.values)

        def lay():
            for field, width in bands:
                piece.seam(field(piece.values), width, BAND)
            piece.material[piece.material == CLOTH] = SKIN

        within(piece, piece.values["region"], lay)
        piece.binding(piece.values["region"], bind, role)
    return step


def grid_at(x, height):
    """Split the cloth along one upright and one level line, so that panels meet in a clean corner."""
    def step(piece, block):
        piece.cut(piece.values["mm"] - x, CLOTH)
        piece.cut(piece.values["h"] - height, CLOTH)
    return step


def relief(piece, block, height):
    """Raise the outer cloth by a height in millimetres and tilt its normals by the slope of that height."""
    v = piece.values
    points = 1000 * (piece.points - [0, block.hip, 0])
    slope = np.column_stack([(height(points + step) - height(points - step)) / 2 for step in np.eye(3)])
    normal = v["normal"]
    v["outer"] = v["outer"] + 0.001 * height(points)[:, None] * normal
    slope -= np.sum(slope * normal, axis=1)[:, None] * normal
    tilted = normal - slope
    v["normal"] = tilted / np.linalg.norm(tilted, axis=1)[:, None]


def calm(piece):
    """Fade folds out towards every edge and the shared ring at the waist."""
    v = piece.values
    free = np.minimum(v["neck"], v["arm"]) if "neck" in v else v["hem"]
    return fade(4, 24, free) * fade(3, 24, abs(v["h"] - 150))


def gathers(line, low, high, *, reach=90, pitch=19, depth=3.2, slope=0.5, mirrored=False):
    """Draw the cloth together along an upright channel. The folds climb away from it and fade out."""
    def beside(x):
        return abs((abs(x) if mirrored else x) - line)

    def step(piece, block):
        def patch(v):
            return np.maximum.reduce((beside(v["mm"]) - reach, low - v["h"], v["h"] - high)) + behind(v)

        levels = np.arange(low, high + abs(slope) * reach, pitch / 2)
        within(piece, patch(piece.values), lambda: grid(piece, lambda v: v["h"] + slope * beside(v["mm"]), levels))
        v = piece.values
        across = beside(v["mm"])
        mask = calm(piece) * fade(reach, reach * 0.35, across) * fade(2, 9, across) * fade(0.7, 0.35, v["rear"])
        mask = mask * fade(low, low + 20, v["h"]) * fade(high, high - 20, v["h"])
        relief(piece, block, lambda p: depth * mask * (
            1 + np.cos(2 * np.pi * (p[:, 1] + slope * beside(p[:, 0])) / pitch)) / 2)
    return step


def cowl(levels, *, depth=9, sag=0.0035, spread=105):
    """Let the front fall in hanging folds below a wide neckline, each lower than the last."""
    def curve(x, y):
        return y - sag * np.minimum(abs(x), spread)**2

    def step(piece, block):
        levels_cut = np.arange(min(levels) - 24, max(levels) + 25, 10)
        patch = abs(piece.values["mm"]) - spread + behind(piece.values)
        within(piece, patch, lambda: grid(piece, lambda v: curve(v["mm"], v["h"]), levels_cut))
        mask = calm(piece) * fade(spread, spread * 0.5, abs(piece.values["mm"])) * fade(0.5, 0.2, piece.values["rear"])
        relief(piece, block, lambda p: mask * sum(
            depth * np.exp(-((curve(p[:, 0], p[:, 1]) - level) / 13)**2) for level in levels))
    return step


def puff(depth=16, folds=11):
    """Fill the legs of a bloomer and gather them into the cuffs. Planes through each thigh carry the folds."""
    def step(piece, block):
        def plane(turn):
            return lambda v: np.cos(turn) * (abs(v["mm"]) - 92) + np.sin(turn) * (v["depth"] + 30)

        below = piece.values["h"] - 100
        within(piece, below, lambda: [grid(piece, plane(np.pi * i / folds), (0,)) for i in range(folds)])
        within(piece, piece.values["h"] - 100, lambda: grid(piece, lambda v: v["h"], np.arange(-160, 100, 34)))
        v = piece.values
        mask = fade(6, 60, v["hem"]) * fade(108, 30, v["h"]) * fade(12, 70, abs(v["mm"]))

        def height(p):
            angle = np.arctan2(p[:, 2] + 30, abs(p[:, 0]) - 92)
            return mask * depth * (1 + 0.14 * np.cos(2 * folds * angle / 2))
        relief(piece, block, height)
    return step
