"""True front cut-outs measured in millimetres from the shoulder joint."""

import numpy as np

from complexion import fade
from layers_mesh import boundary, relax
from layers_sport import stitch
from underwear.bras import scoop
from underwear.finish import skin
from underwear.panels import Panels, SKIN


OPEN = {"heart", "cabana", "ruche", "revers"}


def opening(model, style):
    """Keep the back and shoulder seams independent from the front neckline."""
    width, shoulder, _ = model.joints["upperarm_r"]
    x, y, z = model.points.T
    x, y = abs(x) * 175 / width, 1000 * (y - shoulder)
    if style == "heart":
        edge = -88 + 36 * np.exp(-((x - 67) / 34)**2) - 50 * np.exp(-(x / 36)**2)
        distance = scoop(x, y, 83, edge, 16)
    elif style == "cabana":
        distance = scoop(x, y, 103, -103, 10)
    elif style == "ruche":
        distance = scoop(x, y, 83, -129, 83)
    elif style == "revers":
        distance = np.maximum(x - 87, (1.79 * x - y - 166) * 0.55)
    return np.maximum(distance * 0.001, z + 0.064)


def expose(model, number, exposed, unpainted, values, smooth, shapes):
    """Keep the painted OBJ corners and borrow the shared collar swatch only below their edge."""
    uv = model.body.uv[model.body.triangles[exposed, :, 1]]
    uv[unpainted[exposed]] = -1
    data = dict(points=values[:, :3], normal=smooth, weights=values[:, 15:], **shapes)
    piece = Panels(model.faces[exposed], uv, data)
    piece.material.fill(SKIN)
    skin(piece, model, f"dressTrim{number}", gradient=True)


def sweetheart(model, values, cloth, skin, border, edge):
    """Resew after bending the lobes so no strand cuts across a valley at the straps."""
    points = values[:, :3]
    width, shoulder, _ = model.joints["upperarm_r"]
    faces = np.vstack((cloth, skin))
    free = np.setdiff1d(faces, boundary(skin))
    x, y, z = points.T
    along = abs(x) * 0.175 / width
    arch = 0.026 * np.exp(-((along - 0.032) / 0.026)**2) - 0.043 * np.exp(-((along - 0.087) / 0.032)**2)
    lift = arch * fade(-0.068, -0.120, z) * fade(0.164, 0.020, abs(y - shoulder + 0.045))
    lift[np.setdiff1d(boundary(skin), cloth)] = 0
    shift = relax(lift[:, None], faces, 5, free)
    ids = np.unique(faces)
    points[ids, 1:] += shift[ids] * [1, 0.52]
    neckline = np.isin(cloth, edge).any(axis=1)
    cloth[neckline] = list(stitch(points, border, edge))
    values = relax(values, cloth, 2, border)
    adjacent = skin[np.isin(skin, edge).any(axis=1)]
    return relax(values, skin, 1, np.setdiff1d(adjacent, boundary(skin)))
