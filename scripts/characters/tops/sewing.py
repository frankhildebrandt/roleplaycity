"""Fold cut edges back onto the skin and combine their trim with the applied details."""

import numpy as np

from dresses.shell import Shell, packed, unit
from gltf import normals
from layers_mesh import boundary
from underwear.finish import export, targets
from underwear.panels import STITCH


def sew(piece, model):
    """Keep weights and morphs identical on the two lips of every turned edge."""
    shell = Shell()
    v = piece.values
    shell.add(packed(v["outer"], targets(piece, model), v["weights"]))
    keep = piece.material >= 0
    faces = piece.faces[keep]
    shell.panel(faces, piece.material[keep, None])
    a, b = boundary(faces).T
    rim, inverse = np.unique((a, b), return_inverse=True)
    inside = shell.rows[0][rim]
    inside[:, :3] = piece.points[rim]
    c, d = shell.add(inside)[inverse.reshape(2, -1)]
    shell.panel(np.column_stack((b, a, c)), STITCH)
    shell.panel(np.column_stack((b, c, d)), STITCH)
    return shell


def garment(model, name, shell, piece):
    """Store the fabric UVs, per-face role and continuous lace coordinate in one draw."""
    rows = np.vstack(shell.rows)
    faces = np.vstack(shell.faces)
    roles = np.vstack(shell.trim)[:, 0]
    points = rows[:, :3]
    deltas = {key: rows[:, 3*i:3*i+3] for i, key in enumerate(targets(piece, model), 1)}
    smooth = normals(points, faces)
    size = len(piece.points)
    smooth[:size] = unit(piece.values["clothNormal"])
    lace = np.zeros(len(rows))
    lace[:size] = piece.values.get("lace", 0)
    weights = rows[:, 3 * (len(deltas) + 1):]
    export(model, name, faces, roles, points, weights, deltas, smooth, lace)
