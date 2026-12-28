"""Fit the tattoo atlas to a smooth, untextured dress form for surface 17."""

from types import SimpleNamespace

import numpy as np

from complexion import fade
from layers_mesh import boundary, relax
from underwear.finish import fit_back, targets, unit
from underwear.panels import Panels


def round_front(piece, block, rows):
    """Use a single convex arc across the front, moving it uniformly for each body morph."""
    x, y, z = piece.points[rows].T
    y = y - block.shoulder + 0.130
    centre = (abs(x) < 0.035) & (abs(y) < 0.025) & (z < -0.110)
    blend = fade(0.145, 0.097, abs(x)) * fade(0.097, 0.050, abs(y)) * fade(-0.082, -0.127, z)
    curve = 1.4
    depth = np.median(z[centre]) + curve * (x*x + y*y)
    piece.points[rows, 2] += blend * (depth - z)
    normal = piece.values["normal"]
    arc = unit(np.column_stack((2 * curve * x, 2 * curve * y, -np.ones_like(x))))
    normal[rows] += blend[:, None] * (arc - normal[rows])
    for key in block.model.deltas:
        delta = piece.values[key][rows, 2]
        piece.values[key][rows, 2] += blend * (np.median(delta[centre]) - delta)


def shell(block):
    """Keep the original tattoo triangles but take every interior sample from the fitted helper."""
    model = block.model
    upper = model.points[model.faces, 1].mean(axis=1) > block.hip + 0.150
    patch = model.body.triangles[block.covered & upper]
    original = block.torso & (block.uv[:, 0, 0] >= 0)
    helper = block.faces[block.torso & ~original]
    faces = patch[:, :, 0]
    rim = boundary(faces)
    assert set(map(tuple, rim)) == set(map(tuple, boundary(helper)))

    combined = np.vstack((block.faces[original], faces))
    uv = np.vstack((block.uv[original], model.body.uv[patch[:, :, 1]]))
    piece = Panels(combined, uv, block.values)
    inside = np.setdiff1d(faces, rim)
    rows = np.searchsorted(np.unique(combined), inside)
    support = np.unique(helper)
    guide = relax(model.points, faces, 4, inside)
    offset = guide[inside, None] - block.values["points"][support]
    kernel = np.exp(-np.sum(offset**2, axis=2) / 0.025**2)
    kernel /= kernel.sum(axis=1, keepdims=True)
    for key, data in piece.values.items():
        data[rows] = kernel @ block.values[key][support]
        piece.values[key] = relax(data, piece.faces, 4, rows)
    round_front(piece, block, rows)
    return piece


def export(block):
    """Only the runtime tattoo mask may supply a texture. The GLB has a solid neutral material."""
    model = block.model
    piece = shell(block)
    fit_back(piece, block)
    uv, indices = np.unique(piece.uv.reshape(-1, 2), axis=0, return_inverse=True)
    corners = np.stack((piece.faces, indices.reshape(-1, 3)), axis=2)
    mesh = SimpleNamespace(uv=uv, triangles=corners, normals=unit(piece.values["normal"]))
    model.library.part("torso17", mesh, piece.points, piece.values["weights"], "",
                       targets=targets(piece, model), visible=False)
    doc = model.library.document
    doc["images"].pop()
    doc["textures"].pop()
    pbr = doc["materials"][-1]["pbrMetallicRoughness"]
    del pbr["baseColorTexture"]
    pbr["baseColorFactor"] = [1, 1, 1, 1]
