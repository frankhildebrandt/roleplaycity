"""Close the waistband and join every exposed cuff to its matching skin edge."""

import numpy as np

from complexion import fade
from dresses.shell import Shell, loops, packed, unit
from gltf import normals
from underwear.finish import export, targets
from underwear.panels import STITCH


def close(shell, edge, inside):
    """Turn a rim inward before closing its lining with the average morphs and weights."""
    ids = shell.add(inside)
    shell.band(ids, edge, STITCH)
    hub = shell.add(inside.mean(axis=0, keepdims=True))
    shell.panel(np.column_stack((np.roll(ids, -1), ids, np.full_like(ids, hub[0]))), STITCH)


def fold_thickness(style):
    """Select the doubled edge thickness for the drape of the fabric."""
    if style in ("palazzo", "linen", "marlene", "culotte", "flounce", "paperbag", "galley", "deck", "ring"):
        return 0.0015
    if style in ("carpenter", "cutoffs", "field", "biker", "rocker", "utility", "patchwork",
                 "oilskin", "gaiter", "mural"):
        return 0.003
    return 0.002


def turned(shell, edge, rim, style, *, cropped=False):
    """Turn a folded cuff back inside, retaining the attachment to the leg."""
    thickness = fold_thickness(style)
    lip = rim.copy()
    inward = unit((lip[:, :3].mean(axis=0) - lip[:, :3]) * [1, 0, 1])
    lip[:, :3] += thickness * inward
    inner = shell.add(lip)
    shell.band(inner, edge, STITCH)
    if cropped:
        lining = lip.copy()
        lining[:, :3] += (0.010 - thickness) * inward
        lining[:, 1] += 0.012
        upper = shell.add(lining)
        shell.band(upper, inner, STITCH)
        return upper
    return inner


def sew(piece, model, cut, *, folded=False):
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
        seam = turned(shell, edge, facing, cut.style, cropped=cut.cropped) if folded else edge
        if cut.cropped:
            facing[:, :3] = piece.points[edge]
            shell.band(shell.add(facing), seam, STITCH)
        else:
            facing += 0.27 * (facing.mean(axis=0) - facing)
            facing[:, 1] += 0.035 if folded else 0.008
            close(shell, seam, facing)
    return shell


def under_shirt(points, faces, hip):
    """Recess fasteners under legacy shirts and span the open front of the short suit jacket."""
    height = points[:, 1] - hip
    rise = height[faces].max()
    tuck = 0.18 * fade(-0.097, 0.006, height)
    shift = -(points + [0, 0, 0.026]) * [1, 0, 1] * tuck[:, None]
    shift[:, 1] = (0.125 - rise) * np.maximum(0, height + 0.020) / (rise + 0.020)
    return shift


def garment(shell, model, name, surface=None):
    """Store the print, seam and trim regions on UV1 without splitting the draw call."""
    rows, faces = np.vstack(shell.rows), np.vstack(shell.faces)
    roles = np.vstack(shell.trim)[:, 0]
    points = rows[:, :3]
    keys = (*model.deltas, "backEase")
    deltas = {key: rows[:, 3*i:3*i+3] for i, key in enumerate(keys, 1)}
    deltas["underShirt"] = under_shirt(points, shell.faces[0], model.joints["pelvis"][1])
    smooth = normals(points, faces)
    size = len(shell.rows[0])
    smooth[:size] = normals(points[:size], shell.faces[0]) if surface is None else surface
    weights = rows[:, 3 * (1 + len(keys)):]
    export(model, name, faces, roles, points, weights, deltas, smooth, np.zeros(len(rows)))
