"""Fold the cut edges themselves so the turn-ups and flounces follow the two rigs."""

import numpy as np

from complexion import fade
from dresses.bindings import shifted
from dresses.shell import loops, unit
from dresses.skirt import sample
from gltf import normals
from underwear.panels import BAND, CLOTH, STITCH


def hemline(piece, cut):
    """Shape the bound edge, following the lower back where short panels drop towards the hips."""
    v = piece.values
    x = 1000 * v["outer"][:, 0]
    back = v["back"]
    front = (1 - back) * fade(100, 0, v["gap"])
    if cut.style == "atelier_quay":
        rise = -42 * front
    elif cut.style == "atelier_spencer":
        rise = -31 * back * fade(119, 0, abs(x))
    elif cut.style == "atelier_box":
        rise = 44 * front
    elif cut.style == "atelier_windward":
        rise = -52 * back * fade(0, 76, abs(x)) * fade(162, 85, abs(x))
    elif cut.style == "atelier_light":
        rise = 0.31 * x
    elif cut.style == "atelier_barometer":
        rise = 80 * front
    else:
        rise = 83 * back * fade(72, 0, abs(x))
    blend = fade(163, 0, v["hem"]) * fade(0.35, 0.06, v["arm"])
    v["outer"][:, 1] += 0.001 * rise * blend
    if cut.style in ("atelier_spencer", "atelier_windward"):
        v["outer"][:, 2] -= 0.00032 * rise * blend * fade(0.086, 0.048, v["outer"][:, 2])
    hem = blend > 0
    v["clothNormal"][hem] = normals(v["outer"], piece.faces)[hem]


def turnups(panel, height, flare):
    """Turn a cuff towards the elbow around the normal of its own wrist ring."""
    shell = panel.shell
    _, left, right = sorted(loops(shell.faces[0]), key=len, reverse=True)
    for rim in (left, right):
        wrist = shell.rows[0][rim]
        points = wrist[:, :3] - wrist[:, :3].mean(axis=0)
        axis = unit(np.cross(points, np.roll(points, -1, axis=0)).sum(axis=0))
        radial = unit(points)
        foot = shifted(wrist, 0.004 * radial)
        top = shifted(wrist, 0.001 * (height * axis + flare * radial))
        line = shifted(top, -0.006 * axis + 0.001 * radial)
        inside = shifted(wrist, 0.0005 * height * axis - 0.004 * radial)
        shell.facing([foot, line, top], [BAND, STITCH], inside)


def peplum(panel):
    """Fan the waist into short rippling pleats that lengthen over the back."""
    shell = panel.shell
    edge = shell.rows[0][max(loops(shell.faces[0]), key=len)]
    hem = edge[edge[:, 1] < edge[:, 1].min() + 0.001]
    angle = np.linspace(0.35, 2 * np.pi - 0.35, 81)
    waist = sample(hem, angle)
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    fold = np.cos(14 * angle)
    back = fade(0, 0.6, radial[:, 2])
    flare = (0.038 + 0.014 * fold + 0.020 * back)[:, None] * radial
    flare[:, 1] = -0.091 + 0.027 * np.cos(angle) - 0.006 * fold
    seam = shifted(waist, 0.004 * radial + [0, 0.008, 0])
    lower = shifted(waist, flare)
    piping = shifted(lower, [0, -0.007, 0])
    lining = shifted(waist, 0.5 * flare - 0.009 * radial)
    shell.facing([seam, lower, piping], [CLOTH, BAND], lining, closed=False)
