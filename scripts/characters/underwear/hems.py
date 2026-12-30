"""Leave loose shorts open around the thigh. Fitted briefs keep their elastic on the skin."""

import numpy as np

import layers_drape
from bottoms.sewing import cuffs
from complexion import fade
from dresses.shell import loops
from layers_mesh import boundary
from tops.sewing import garment as stitched, join_skin, surface
from underwear import finish
from underwear.panels import LEGS, Panels


def openings(faces, hem):
    """Find the two leg rims by their distance in millimetres from the pattern edge."""
    rims = [edge for edge in loops(faces) if abs(hem[edge]).max() < 0.35]
    assert len(rims) == 2, len(rims)
    return rims


def underlap(piece, rims, *, hem="hem", height="y"):
    """Extend the exposed thighs beneath each scallop without exposing the pelvic fitting surface."""
    below = piece.values[hem][piece.faces].min(axis=1) < 60
    legs = Panels(piece.faces[below], piece.uv[below], piece.values)
    beside = np.maximum(0, 1000 * abs(legs.points[:, 0]) - 62)
    legs.cut(np.maximum(legs.values[hem] - 55, 110 + legs.values[height] - 1.4 * beside), LEGS)
    tuck = 0.16 * fade(0, 50, legs.values[hem])
    for rim in rims:
        edge = piece.points[rim]
        centre = (edge.max(axis=0) + edge.min(axis=0)) / 2
        side = legs.points[:, 0] * centre[0] > 0
        legs.points[side] += tuck[side, None] * (centre - legs.points[side]) * [1, 0, 1]
    piece.legs = legs


def loosen(piece, ease):
    """Prepare the thigh behind a woven hem once its ease in millimetres clears the skin."""
    if ease >= 4:
        underlap(piece, openings(piece.faces[piece.material >= 0], piece.values["hem"]))


def turn(shell, piece, rims, hem, style, *, folded=False):
    """Face the two free hems, sew every other rim to the skin and let the legs hang."""
    edges = boundary(shell.faces[0])
    free = np.concatenate(rims)
    join_skin(shell, piece, edges[~np.isin(edges[:, 0], free)])
    cuffs(shell, rims, hem, style, folded=folded)
    layers_drape.release(shell, piece, free, stiffness=1.35, lining=0.003)


def garment(piece, model, name):
    """Sew loosened shorts with free legs and every other piece as a fitted one."""
    if piece.legs is None:
        return finish.garment(piece, model, name)
    v = piece.values
    v["clothNormal"] = v["normal"]
    shell = surface(piece, model)
    turn(shell, piece, openings(shell.faces[0], v["hem"]), v["hem"], "boxer")
    stitched(model, name, shell, piece)
