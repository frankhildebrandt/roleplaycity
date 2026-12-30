"""Fit the cut panels to the same continuous skin and UV islands as the separate tops."""

import numpy as np

from complexion import fade
from dresses.shell import Shell, loops, packed
from layers_mesh import relax
from tops.edges import open_rim, underlap
from tops.tailor import cuff, fullness
from underwear.finish import skin
from underwear.panels import BAND, BUTTON, LEGS, SKIN, STITCH

from .cuts import openings


def shape(piece, block, cut):
    """Fit the concert collar close to the skin and release the fabric over ribs and sleeves."""
    x, y, z = piece.points.T
    armhole = np.hypot(abs(x) - block.width, y - block.shoulder + 0.098)
    ease = 0.005 + (cut.ease - 0.005) * fade(0.045, 0.125, armhole)
    if cut.style == "concert":
        torso = fade(0.255, 0.170, abs(x)) * fade(0.094, 0.287, block.shoulder - y)
        angle = np.arctan2(x, -z - 0.033)
        ease += (0.019 + 0.017 * np.sin(angle)**2 + 0.004 * np.cos(8 * angle)) * torso
        ease += 0.001 * fullness(piece, block.model, cut)
        ease = 0.004 + (ease - 0.004) * fade(5, 80, piece.values["neck"])
    outward = relax(piece.values["normal"], piece.faces, 5)
    outward[:, 0] *= fade(0, 0.045, abs(x))
    piece.values["outer"] = piece.points + ease[:, None] * outward


def trim(piece, cut):
    """Cut through the surface for the orbit window, then bind the real exposed edges."""
    v, style = piece.values, cut.style
    if style == "orbit":
        edge = np.hypot(0.49 * (v["x"] + 111), v["drop"] - 228 + 0.19 * (v["x"] + 111)) - 45
        v["orbit"] = edge
        piece.cut(edge, SKIN)
        piece.binding(v["orbit"], 7, BUTTON)
    width = {"concert": 15, "zip": 10, "studs": 14, "tails": 23, "prism": 15}.get(style, 6)
    piece.binding(v["neck"], width, BUTTON if style in ("chain", "fringe") else BAND)
    sleeve = {"concert": 18, "orbit": 34, "tails": 42}.get(style, 7)
    piece.binding(v["arm"], sleeve, BAND if cut.sleeve else STITCH)
    if style == "concert":
        piece.seam(v["arm"] - 26, 5, BAND)
    elif style == "zip":
        piece.cut(101 - abs(v["x"]) - 0.030 * (v["drop"] - 190), 5)
    elif style == "corset":
        x = abs(v["x"])
        piece.cut(104 - x - 0.12 * (v["drop"] - 200), STITCH)
    elif style == "prism":
        piece.cut(v["drop"] - 212 + 0.79 * abs(v["x"]), 5)


def sew(block, cut, number):
    """Bind the fitted edges, hang the concert sleeves free and leave the waist for the skirt."""
    model = block.model
    waist = model.joints["spine_02"][1]
    above = block.values["points"][block.faces, 1].mean(axis=1) > block.hip + 0.070
    piece = block.piece(above)
    x, y, z = piece.points.T
    side, drop = x * 175 / block.width, (block.shoulder - y) * 1000
    neck, arm = openings(cut, side, drop, fade(-0.055, 0.008, z))
    if cut.sleeve:
        sleeve = np.maximum(cuff(piece.points, model.joints, cut.sleeve), 190 - abs(side))
        arm = np.where(side < 0, arm, sleeve) if cut.style == "orbit" else sleeve
    v = piece.values
    v.update(x=side, drop=drop, neck=neck, arm=arm)
    shape(piece, block, cut)
    piece.cut(1000 * np.maximum(y - waist, abs(x) - 0.25), LEGS)
    for edge in ("arm", "neck"):
        piece.cut(v[edge], SKIN)
    trim(piece, cut)
    shell = Shell()
    shell.add(packed(v["outer"], {key: v[key] for key in model.deltas}, v["weights"]))
    keep = piece.material >= 0
    shell.panel(piece.faces[keep], piece.material[keep, None])
    edges = list(loops(shell.faces[0]))
    seam, = [r for r in edges if np.max(abs(piece.points[r, 1] - waist)) < 0.001]
    shell.rows[0][seam, 1] = waist
    for edge in edges:
        if edge is seam:
            continue
        if cut.style == "concert" and np.median(v["sleeve"][edge]) > 0.5:
            open_rim(shell, piece, edge, 0.0014, BAND)
        elif cut.style in ("concert", "tails"):
            inside = shell.rows[0][edge]
            inside[:, :3] = piece.points[edge]
            shell.band(shell.add(inside), edge, STITCH)
        else:
            piece.points[edge] += 0.35 * (v["outer"][edge] - piece.points[edge])
            shell.rows[0][edge, :3] = piece.points[edge]
    if cut.style == "concert":
        underlap(piece, np.maximum(v["arm"] - 94, 100 * (0.28 - v["sleeve"])))
    skin(piece, model, f"dressTrim{number}")
    return shell, seam, piece
