"""Assemble the garment surface, turned edges and decorations on one weighted shell."""

import numpy as np

import layers_drape
from dresses.shell import Shell, packed, unit
from gltf import normals
from layers_mesh import boundary
from underwear.finish import export, targets
from underwear.panels import STITCH

from . import edges


def surface(piece, model):
    """Keep the original panel indices for trim placement and the matching skin."""
    shell = Shell()
    v = piece.values
    shell.add(packed(v["outer"], targets(piece, model), v["weights"]))
    keep = piece.material >= 0
    shell.panel(piece.faces[keep], piece.material[keep, None])
    return shell


def sew(piece, model, cut=None):
    """Turn loose hems inwards, keeping close-fitting bindings on their skin seam."""
    if cut:
        edges.fit(piece, cut)
    shell = surface(piece, model)
    if cut:
        edges.turn(shell, piece, cut)
    else:
        join_skin(shell, piece, boundary(shell.faces[0]))
    return shell


def join_skin(shell, piece, seams):
    """Close only the fitted bindings that share a seam with visible skin."""
    a, b = seams.T
    rim, inverse = np.unique((a, b), return_inverse=True)
    inside = shell.rows[0][rim]
    inside[:, :3] = piece.points[rim]
    lining = shell.add(inside)
    shell.bindings.append((rim, lining))
    c, d = lining[inverse.reshape(2, -1)]
    shell.panel(np.column_stack((b, a, c)), STITCH)
    shell.panel(np.column_stack((b, c, d)), STITCH)


def garment(model, name, shell, piece, *, flat_trim=False, grain=None):
    """Store the fabric UVs, per-face role and continuous lace coordinate in one draw."""
    rows = np.vstack(shell.rows)
    faces = np.vstack(shell.faces)
    roles = np.vstack(shell.trim)[:, 0]
    points = rows[:, :3]
    deltas = {key: rows[:, 3*i:3*i+3] for i, key in enumerate(targets(piece, model), 1)}
    smooth = normals(points, np.vstack(shell.faces + 3 * shell.outside) if flat_trim else faces)
    size = len(piece.points)
    smooth[:size] = unit(piece.values["clothNormal"])
    lace = np.zeros(len(rows))
    lace[:size] = piece.values.get("lace", 0)
    weights = rows[:, 3 * (len(deltas) + 1):]
    export(model, name, faces, roles, points, weights, deltas, smooth, lace,
           fabric_uv=grain(points) if grain else None,
           fringe=getattr(shell, "fringe", ()), drape=layers_drape.motion(shell, points))
    if hasattr(shell, "underlap"):
        edges.underlap(piece, shell.underlap)
