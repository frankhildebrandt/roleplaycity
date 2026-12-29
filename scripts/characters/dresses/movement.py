"""Finish each dress around the knees, heels and hands after weighting the shared skirt."""

import numpy as np

from complexion import fade

from .contour import contour


def clear_hands(points, hip, gender, depth):
    """Press the side folds under the fingertips throughout the breathing cycle."""
    x, y, z = points.T
    reach = 0.217 if gender == "male" else 0.122
    palm = fade(-0.045, 0.085, hip - y) * fade(reach + 0.22, reach - 0.01, hip - y)
    side = fade(-0.215, -0.119, z) * fade(0.085, 0, z)
    x -= np.sign(x) * depth * palm * side * fade(0.085, 0.16, abs(x))


def finish_edge(model, cut, points, hip, knee):
    """Reserve room along the low side of bias cuts and around narrower knee seams."""
    x, y, z = points.T
    hem = hip * cut.hem
    edge = fade(hem + 0.19, hem + 0.055, y)
    if cut.style in ("fan", "punk"):
        width = 0.023 if cut.style == "fan" else 0.012
        x += width * np.sign(x) * edge * fade(0.043, 0.16, abs(x))
    elif cut.style == "sundress":
        z -= 0.018 * edge * fade(-0.02, -0.16, z)
    elif cut.style == "sheath" and model.gender == "male":
        y += 0.034 * edge * fade(-0.02, -0.16, z) * fade(0.21, 0.095, abs(x))
    if cut.style in ("sundress", "sheath") and model.gender == "male":
        side = fade(-0.14, -0.024, z) * fade(0.12, 0.20, abs(x))
        x += 0.009 * np.sign(x) * side * fade(hip - 0.22, knee + 0.17, y)


def settle(model, cut, row):
    """Press the folds in below the hands, then lay the finished row around the legs."""
    hip, knee = model.joints["thigh_r"][1], model.joints["calf_r"][1]
    points = row[:, :3]
    clear_hands(points, hip, model.gender, 0.018)
    finish_edge(model, cut, points, hip, knee)
    contour(model).clear(points)
