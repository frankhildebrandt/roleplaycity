"""Close the waistband and join every exposed cuff to its matching skin edge."""

import numpy as np

from complexion import fade
from dresses.shell import Shell, loops, packed
from gltf import normals
from underwear.finish import export, targets
from underwear.panels import STITCH


def close(shell, edge, inside):
    """Turn a rim inward before closing its lining with the average morphs and weights."""
    ids = shell.add(inside)
    shell.band(ids, edge, STITCH)
    hub = shell.add(inside.mean(axis=0, keepdims=True))
    shell.panel(np.column_stack((np.roll(ids, -1), ids, np.full_like(ids, hub[0]))), STITCH)


def sew(piece, model, cut):
    """Keep both copies of a hem vertex coincident after morphing and skinning."""
    shell = Shell()
    v = piece.values
    rows = packed(v["outer"], targets(piece, model), v["weights"])
    shell.add(rows)
    cloth = piece.material >= 0
    faces = piece.faces[cloth]
    shell.panel(faces, piece.material[cloth, None])
    rings = sorted(loops(faces), key=lambda r: v["d"][r].mean())
    waist, left, right = rings
    inside = rows[waist].copy()
    inside += 0.29 * (inside.mean(axis=0) - inside)
    inside[:, 1] -= 0.008
    close(shell, waist, inside)
    for edge in (left, right):
        facing = rows[edge].copy()
        if cut.cropped:
            facing[:, :3] = piece.points[edge]
            shell.band(shell.add(facing), edge, STITCH)
        else:
            facing += 0.27 * (facing.mean(axis=0) - facing)
            facing[:, 1] += 0.008
            close(shell, edge, facing)
    return shell


def under_shirt(points, faces, hip):
    """Recess fasteners under legacy shirts and span the open front of the short suit jacket."""
    height = points[:, 1] - hip
    rise = height[faces].max()
    tuck = 0.18 * fade(-0.097, 0.006, height)
    shift = -(points + [0, 0, 0.026]) * [1, 0, 1] * tuck[:, None]
    shift[:, 1] = (0.125 - rise) * np.maximum(0, height + 0.020) / (rise + 0.020)
    return shift


def garment(shell, model, name):
    """Store the print, seam and trim regions on UV1 without splitting the draw call."""
    rows, faces = np.vstack(shell.rows), np.vstack(shell.faces)
    roles = np.vstack(shell.trim)[:, 0]
    points = rows[:, :3]
    keys = (*model.deltas, "backEase")
    deltas = {key: rows[:, 3*i:3*i+3] for i, key in enumerate(keys, 1)}
    deltas["underShirt"] = under_shirt(points, shell.faces[0], model.joints["pelvis"][1])
    smooth = normals(points, faces)
    size = len(shell.rows[0])
    smooth[:size] = normals(points[:size], shell.faces[0])
    weights = rows[:, 3 * (1 + len(keys)):]
    export(model, name, faces, roles, points, weights, deltas, smooth, np.zeros(len(rows)))
