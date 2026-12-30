"""Fit the waistband and turn each trouser hem back into its own leg."""

import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components

import layers_drape
from complexion import fade
from dresses.shell import Shell, loops, packed, unit
from gltf import normals
from underwear.finish import export, targets
from underwear.panels import CLOTH, SKIN, STITCH, Panels


def waistband(shell, edge, inside):
    """Keep the hidden waist insert beneath the torso through both shirt fits."""
    inside += 0.29 * (inside.mean(axis=0) - inside)
    inside[:, 1] -= 0.008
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


def reaching(faces, rim):
    """Keep the pieces of the return that touch the rim, dropping islands cut off by a steep flare."""
    i, j = faces.ravel(), np.roll(faces, -1, axis=1).ravel()
    size = max(faces.max(), rim.max()) + 1
    _, labels = connected_components(coo_matrix((np.ones(len(i)), (i, j)), shape=(size, size)), directed=False)
    return faces[np.isin(labels[faces[:, 0]], labels[rim])]


def cuffs(shell, edges, hem, style, folded, *, lining=6):
    """Trace the return on the actual outer binding so even a steep flare stays hollow."""
    width = 12 if folded else 7
    faces = shell.faces[0]
    band = faces[hem[faces].min(axis=1) < width + 0.35]
    source = np.unique(band)
    blank = Panels(band, np.zeros((*band.shape, 2)), {"points": shell.rows[0], "hem": hem})
    blank.cut(width - blank.values["hem"], SKIN)
    facing = reaching(blank.faces[blank.material == CLOTH], np.searchsorted(source, np.concatenate(edges)))
    rows = blank.points
    for edge in edges:
        rim = shell.rows[0][edge, :3]
        middle = (rim.min(axis=0) + rim.max(axis=0)) / 2
        leg = rows[:, 0] * middle[0] > 0
        rows[leg, :3] += fold_thickness(style) * unit((middle - rows[leg, :3]) * [1, 0, 1])
    inner = shell.add(rows)
    shell.bindings.append((source, inner[:len(source)]))
    shell.panel(inner[facing[:, ::-1]], lining)
    for edge in edges:
        shell.band(inner[np.searchsorted(source, edge)], edge, STITCH)


def sew(piece, model, cut, *, folded=False):
    """Keep the two plies at a fixed distance as the leg moves and changes shape."""
    shell = Shell()
    v = piece.values
    rows = packed(v["outer"], targets(piece, model), v["weights"])
    shell.add(rows)
    keep = piece.material >= 0
    faces = piece.faces[keep]
    shell.panel(faces, piece.material[keep, None])
    waist, left, right = sorted(loops(faces), key=lambda r: v["d"][r].mean())
    waistband(shell, waist, rows[waist])
    cuffs(shell, (left, right), v["hem"], cut.style, folded)
    layers_drape.release(shell, piece, np.concatenate((left, right)), stiffness=fold_thickness(cut.style) / 0.0015)
    return shell


def under_shirt(points, faces, hip, *, rise=None):
    """Recess fasteners under legacy shirts and span the open front of the short suit jacket."""
    height = points[:, 1] - hip
    if rise is None:
        rise = height[faces].max()
    tuck = 0.18 * fade(-0.097, 0.006, height)
    shift = -(points + [0, 0, 0.026]) * [1, 0, 1] * tuck[:, None]
    shift[:, 1] = (0.125 - rise) * np.maximum(0, height + 0.020) / (rise + 0.020)
    return shift


def garment(shell, model, name, surface=None, *, rise=None):
    """Store the print, seam and trim regions on UV1 without splitting the draw call."""
    rows, faces = np.vstack(shell.rows), np.vstack(shell.faces)
    roles = np.vstack(shell.trim)[:, 0]
    points = rows[:, :3]
    keys = (*model.deltas, "backEase")
    deltas = {key: rows[:, 3*i:3*i+3] for i, key in enumerate(keys, 1)}
    deltas["underShirt"] = under_shirt(points, shell.faces[0], model.joints["pelvis"][1], rise=rise)
    smooth = normals(points, faces)
    size = len(shell.rows[0])
    smooth[:size] = normals(points[:size], shell.faces[0]) if surface is None else surface
    weights = rows[:, 3 * (1 + len(keys)):]
    export(model, name, faces, roles, points, weights, deltas, smooth, np.zeros(len(rows)),
           drape=layers_drape.motion(shell, points))
