"""Fit the closed toe of the opaque compression knit to an otherwise bare foot."""

from types import SimpleNamespace

import numpy as np

from complexion import fade
from dresses.shell import loops
from gltf import normals
from layers_feet import barefoot, taper, toe_cap
from layers_mesh import Patch


def feet(model):
    """Keep the original skin chart and shin seam down to the last common metatarsal ring."""
    bare = barefoot(model, model.points)
    smooth = normals(bare, model.faces)
    ankle = model.points[model.faces, 1].mean(axis=1) < 0.20
    keep = ankle & (model.source[model.faces, 2].mean(axis=1) < 0.978)
    thickness = 0.0014 * fade(0.165, 0.105, bare[:, 1])
    outer = bare + thickness[:, None] * smooth
    outer[:, 1] = np.maximum(0, outer[:, 1])
    piece = Patch(model.faces[keep], outer, model.weights, model.deltas)
    for ring in loops(piece.faces):
        if piece.points[ring, 1].max() < 0.12:
            angle = np.linspace(0, 2 * np.pi, len(ring), endpoint=False)
            piece.uv[ring] = 0.030 * np.column_stack((np.cos(angle), np.sin(angle)))
    toe_cap(piece, model)
    y = piece.points[:, 1]
    piece.shapes["tucked"] = taper(piece.points, model.joints["foot_r"], 0.38 * fade(0.103, 0.188, y))
    adjusted = normals(piece.points, piece.faces)
    high = np.flatnonzero(y > 0.17)
    adjusted[high] = smooth[piece.ids[high]]
    piece.uv[:, 0] += 0.05 * np.sign(piece.points[:, 0])
    uv = np.vstack((model.body.uv, piece.uv + [0.5, 0.5]))
    charts = piece.faces + len(model.body.uv)
    charts[:keep.sum()] = model.body.triangles[keep, :, 1]
    mesh = SimpleNamespace(uv=uv, triangles=np.stack((piece.faces, charts), axis=2),
                           normals=adjusted, secondary=np.zeros_like(piece.uv))
    targets = {key: value for key, value in piece.shapes.items() if np.any(abs(value) > 1e-7)}
    model.library.part("stockingFeet27", mesh, piece.points, piece.weights, f"layers-{model.gender}11.jpg",
                       colors=np.zeros_like(piece.points), targets=targets, visible=False)
