"""Small-scale tailoring patterns for the bodices and skirts."""

import numpy as np

from . import couture, finishing
from .applique import Surface
from .sweep import hem_at


def line(a, b, count=12):
    return np.linspace(a, b, count)


def bow(front, x, y, scale=1):
    """Fan the two loops either side of the knot and let the tails lie on the skirt."""
    for side in (-1, 1):
        reach = np.linspace(0.005, 0.055, 5)
        width = 0.008 + 0.018 * np.sin(20 * reach)
        centre = np.column_stack((side * reach, reach * 0.22))
        seam = np.column_stack((np.zeros_like(width), width))
        front.patch([x, y] + scale * (centre - seam), [x, y] + scale * (centre + seam), 1, 0.013)
        end = [x + side * scale * 0.041, y - scale * (0.117 + side * 0.018)]
        front.tape(line([x, y], end), 0.017 * scale, 1, 0.008)
    front.button(x, y, 0.012 * scale, 0.016)


def collar(front, shoulder, style):
    """Lay the collar points over the button stand. The polo has only a short placket."""
    span = 1 if style == "shirt" else 0.83
    for side in (-1, 1):
        x = span * side
        seam = line([0.004 * side, shoulder - 0.037], [0.081 * side, shoulder + 0.032], 8)
        fold = line([0.055 * x, shoulder - 0.101 * span], [0.117 * x, shoulder + 0.011], 8)
        front.patch(seam, fold, 1, 0.009, 5)
        front.tape(fold, 0.004, 2, 0.011)


def placket(front, top, end, count):
    front.tape(line([0, top], [0, end], 1 + 4 * count), 0.025, 1)
    for y in np.linspace(top - 0.023, end + 0.023, count):
        front.button(0, y, lift=0.008)


def pocket(front, x, y, width):
    """Bind the sides of a single pocket panel, folding the opening over the top."""
    w = width / 2
    sides = [line([x + s * w, y], [x + s * w, y - width]) for s in (-1, 1)]
    front.patch(*sides, 0, 0.005, 7)
    for outside in sides:
        front.tape(outside, 0.004, 2, 0.008)
    front.tape(line([x - w, y], [x + w, y]), 0.014, 1, 0.010)


def lapels(front, shoulder, style):
    """Fold a square sailor collar or a long embroidered kaftan front into the V."""
    sailor = style == "sailor"
    point = shoulder - (0.148 if sailor else 0.246)
    for side in (-1, 1):
        edge = 0.128 if sailor else 0.090
        seam = line([0.079 * side, shoulder + 0.014], [0, shoulder - 0.051], 15)
        outer = line([edge * side, shoulder + 0.010], [side * 0.002, point], 15)
        front.patch(seam, outer, 1, 0.006, 6)
        front.tape(outer, 0.005, 2, 0.008)
    if sailor:
        bow(front, 0, point + 0.027, 0.80)
    else:
        for y in np.linspace(shoulder - 0.065, point, 5):
            front.button(0, y, 0.005, 0.010)


def sailor_flap(back, shoulder):
    """Turn the square collar down over the shoulder blades, with two inset lines of braid."""
    x = np.linspace(-0.129, 0.129, 17)
    top = shoulder - 0.030 + 0.043 * np.sin(x * 13)**2
    y = shoulder - 0.172
    back.patch(np.column_stack((x, top)), np.column_stack((x, np.full_like(x, y))), 1, 0.007, 8)
    for edge in (0.014, 0.025):
        w = 0.129 - edge
        row = line([-w, y + edge], [w, y + edge], 15)
        side = line([-w, shoulder - 0.004], row[0], 10)[:-1]
        path = np.vstack((side, row, side[::-1] * [-1, 1]))
        back.tape(path, 0.005, 0, 0.010)


def decorate(shell, model, cut):
    """Pin the trim of a cut to its bodice. Return an ornament that cannot fit under a jacket."""
    style = cut.style
    front = Surface(shell)
    shoulder = model.joints["upperarm_r"][1]
    waist = model.joints["spine_02"][1]
    hem = shell.rows[-1]
    if style == "aline":
        bow(front, 0.055, waist - 0.030, 0.73)
    elif style == "sheath":
        for side in (-1, 1):
            t = np.linspace(0, 1, 24)
            x = side * (0.105 - 0.043 * np.sin(t * np.pi))
            front.tape(np.column_stack((x, shoulder - 0.024 - 0.53 * t)), 0.003)
        for x in (-0.028, 0.028):
            front.button(x, waist - 0.016)
    elif style == "wrap":
        point = [0.075, waist - 0.030]
        front.tape(line([0.088, shoulder + 0.022], [0, shoulder - 0.160], 16), 0.015, 1)
        front.tape(line([-0.086, shoulder + 0.022], point, 29), 0.021, 1, 0.007)
        front.tape(line(point, [-0.072, hem_at(hem, -0.072) + 0.019], 38), 0.011, 2)
        bow(front, *point, 0.84)
    elif style == "sundress":
        bow(front, 0, shoulder - 0.060, 0.65)
    elif style in ("shirt", "polo"):
        collar(front, shoulder, style)
        if style == "shirt":
            placket(front, shoulder - 0.032, waist - 0.013, 5)
            placket(front, waist - 0.046, hem_at(hem, 0) + 0.017, 8)
            pocket(front, -0.084, shoulder - 0.110, 0.075)
        else:
            placket(front, shoulder - 0.035, shoulder - 0.175, 3)
    elif style == "tennis":
        for side in (-1, 1):
            start, end = [side * 0.114, shoulder + 0.017], [side * 0.096, waist + 0.006]
            front.tape(line(start, end, 24), 0.012, 1)
        front.tape(line([-0.098, waist + 0.006], [0.098, waist + 0.006]), 0.016, 1)
    elif style == "tiered":
        for y in np.linspace(shoulder - 0.056, waist + 0.024, 5):
            front.button(0, y)
    elif style in ("sailor", "kaftan"):
        lapels(front, shoulder, style)
        if style == "sailor":
            sailor_flap(Surface(shell, back=True), shoulder)
    elif style == "knit":
        for x in (0.074, 0.098, 0.122):
            front.button(x, shoulder - 0.014, 0.008)
    elif style == "pinafore":
        for side in (-1, 1):
            front.tape(line([side * 0.115, shoulder + 0.008], [side * 0.08, waist - 0.035], 20), 0.015, 1)
            front.button(side * 0.104, shoulder - 0.055, 0.010, 0.010)
        front.tape(line([-0.081, waist - 0.035], [0.081, waist - 0.035]), 0.012, 1)
        pocket(front, 0, waist - 0.060, 0.153)
    elif style == "cocktail":
        for i in range(3):
            front.tape(line([-0.103, shoulder - 0.180 - i * 0.045],
                            [0.085, shoulder - 0.067 - i * 0.009], 22), 0.008, 1)
        bow(front, 0.083, shoulder - 0.067, 0.73)
    elif style == "evening":
        for i in range(3):
            front.tape(line([-0.118, waist + 0.024 + i * 0.048],
                            [0.089, waist + 0.009 + i * 0.012], 22), 0.006, 2)
        front.button(0.089, waist + 0.021, 0.016, 0.011)
        back = Surface(shell, back=True)
        for y in np.linspace(shoulder - 0.085, waist + 0.016, 8):
            back.button(0, y, 0.005)
    elif style == "ball":
        x = np.linspace(-0.109, 0.109, 26)
        y = shoulder - 0.068 + 0.095 * (x / 0.109)**4 - 0.015 * np.sin(29 * x)**2
        front.tape(np.column_stack((x, y)), 0.010, 1)
        front.button(0, shoulder - 0.071, 0.012, 0.010)
        bow(Surface(shell, back=True), 0, waist - 0.027, 1.33)
    elif style == "gothic":
        couture.gothic(front, shoulder, waist)
    elif style == "punk":
        couture.punk(front, shoulder, waist)
    elif style == "dirndl":
        couture.dirndl(front, shoulder, waist)
        bow(front, -0.071, waist - 0.034, 0.91)
    elif style == "fan":
        return couture.fan(front, shoulder, waist)
    elif style == "heart":
        finishing.heart(front, shoulder, waist)
    elif style == "cabana":
        finishing.cabana(front, waist)
        bow(Surface(shell, back=True), 0, shoulder - 0.137, 0.95)
    elif style == "ruche":
        finishing.ruche(front, shoulder)
    elif style == "revers":
        finishing.revers(front, shoulder, waist)
        front.tape(line([0.060, shoulder - 0.185], [0.060, hem_at(hem, 0.060) + 0.021], 48), 0.005)
