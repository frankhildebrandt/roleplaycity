"""Turn the hems back onto the cut skin and export opaque material regions."""

from types import SimpleNamespace

import numpy as np

from complexion import fade
from layers_mesh import boundary
from underwear.panels import CLOTH, LACE, LEGS, SKIN, STITCH


# Uninked texels matched to exposed seams across all nine layer maps for each body.
SHIRT = {
    "male": ((213, 2026), (1120, 75), (1234, 867)),
    "female": ((507, 85), (507, 85), (737, 1733)),
}
GRADIENT = {
    "male": (((191, 255), (191, 256)), ((1120, 75), (1121, 75)),
             ((1328, 251), (1328, 251)), ((1303, 1569), (1303, 1570))),
    "female": (((738, 1727), (739, 1728)), ((738, 1727), (739, 1728)),
               ((737, 1733), (737, 1733)), ((109, 2016), (104, 2014))),
}


def back_ease(y, z, hip):
    """Follow the lower back of a separate top without moving the seat or side seams."""
    curve = fade(0.234, 0.157, y - hip) * fade(0.025, 0.098, y - hip)
    return 0.023 * curve * fade(0, 0.039, z)


def fit_back(piece, block):
    """Keep the back seam aligned with the trousers and the separate tops."""
    _, y, z = piece.points.T
    piece.values["backEase"] = np.column_stack((np.zeros((len(y), 2)), back_ease(y, z, block.hip)))


def prepare(piece, block, ease=0, lower=False):
    """Add ease in the bind pose before cutting so the lining shares every interpolated edge."""
    v = piece.values
    fit_back(piece, block)
    x, y, z = piece.points.T
    height = y - block.hip
    thickness = 0.0025 + 0.001 * ease * fade(0, -0.19, height) * fade(0.024, 0.089, abs(x))
    if lower:
        inside = fade(0.025, 0, abs(x)) * fade(0.025, 0.009, abs(height + 0.101))
        thickness *= 1 - inside
        tuck = 0.14 * fade(-0.055, 0.020, height)
        v["underShirt"] = -np.column_stack((x, np.zeros_like(y), z + 0.035)) * tuck[:, None]
    v["outer"] = piece.points + thickness[:, None] * v["normal"]


def targets(piece, model):
    return {key: piece.values[key] for key in (*model.deltas, "underShirt", "backEase") if key in piece.values}


def unit(vectors):
    return vectors / np.linalg.norm(vectors, axis=1)[:, None]


def swatches(points, model, material, gradient):
    """Match the collar, underband, waist and thighs without stretching adjacent tattoos."""
    height = points[:, :, 1].mean(axis=1)
    zone = np.where(height > model.joints["upperarm_r"][1] - 0.158, 0, 1)
    zone[height < model.joints["pelvis"][1] + 0.15] = 2
    if not gradient:
        return np.array(SHIRT[model.gender])[zone, None]
    if material == LEGS:
        zone.fill(3)
    front, rear = np.array(GRADIENT[model.gender])[zone].transpose(1, 0, 2)
    blend = fade(-0.120, 0.015 if material == LEGS else -0.035, points[:, :, 2])
    return front[:, None] + blend[:, :, None] * (rear - front)[:, None]


def skin(piece, model, name, material=SKIN, *, gradient=False):
    """Preserve both UV indices at each OBJ seam, including the shared ankle edges."""
    keep = piece.material == material
    faces = piece.faces[keep]
    uv = piece.uv[keep]
    missing = uv[:, 0, 0] < 0
    texels = swatches(piece.points[faces[missing]], model, material, gradient)
    uv[missing] = (texels + 0.5) / 2048
    uv, indices = np.unique(uv.reshape(-1, 2), axis=0, return_inverse=True)
    corners = np.stack((faces, indices.reshape(-1, 3)), axis=2)
    mesh = SimpleNamespace(uv=uv, triangles=corners, normals=unit(piece.values["normal"]),
                           secondary=np.zeros_like(piece.points[:, :2]))
    deltas = {key: data for key, data in targets(piece, model).items() if np.any(abs(data[faces]) > 1e-7)}
    model.library.part(name, mesh, piece.points, piece.values["weights"], f"layers-{model.gender}11.jpg",
                       colors=np.zeros_like(piece.points), targets=deltas, visible=False)


def waist(block):
    """Roll the abdomen into the recessed waistband of the original trousers and shorts."""
    piece = block.piece(block.legs)
    fit_back(piece, block)
    for level in (55, 39, 36, 24):
        piece.material.fill(CLOTH)
        piece.cut(1000 * (piece.points[:, 1] - block.hip) - level, LEGS)
    height = piece.points[:, 1] - block.hip
    taper = fade(0.135, 0.038, height)
    piece.points[:, 0] *= 1 - 0.095 * taper
    piece.points[:, 2] -= 0.095 * (piece.points[:, 2] + 0.005) * taper
    inside = 0.34 * fade(0.039, 0.036, height)
    piece.points[:] -= (piece.points + [0, 0, 0.030]) * [1, 0, 1] * inside[:, None]
    skin(piece, block.model, "waist", CLOTH, gradient=True)


def garment(piece, model, name):
    """Build the facing from the cloth boundary to the exact positions on the skin."""
    selected = piece.material >= 0
    faces = piece.faces[selected]
    edges = boundary(faces)
    rim, inverse = np.unique(edges, return_inverse=True)
    a, b = edges.T
    c, d = inverse.reshape(-1, 2).T + len(piece.points)
    shell = np.vstack((faces, np.column_stack((b, a, c)), np.column_stack((b, c, d))))
    roles = np.append(piece.material[selected], np.full(2 * len(edges), STITCH))

    def lined(data):
        return np.concatenate((data, data[rim]))

    v = piece.values
    positions = np.vstack((v["outer"], piece.points[rim]))
    weights = lined(v["weights"])
    deltas = {key: lined(data) for key, data in targets(piece, model).items() if np.any(abs(data[faces]) > 1e-7)}
    smooth = unit(lined(v["normal"]))
    lace = lined(v.get("lace", np.zeros(len(piece.points))))
    export(model, name, shell, roles, positions, weights, deltas, smooth, lace)


def export(model, name, faces, roles, points, weights, deltas, smooth, lace):
    """Keep the role constant across a triangle. Lace gets a continuous edge-to-join gradient."""
    pairs = np.column_stack((faces.ravel(), np.repeat(roles, 3)))
    unique, corners = np.unique(pairs, axis=0, return_inverse=True)
    vertex, role = unique.T
    x, y, z = points[vertex].T
    uv = np.column_stack((0.13 * np.arctan2(x, -z - 0.035), -y))
    secondary = np.column_stack((role, np.where(role == LACE, lace[vertex], 0)))
    mesh = SimpleNamespace(uv=uv, triangles=np.stack((faces, corners.reshape(-1, 3)), axis=2),
                           uv_detail=secondary, normals=smooth)
    model.library.part(name, mesh, points, weights, "fabrics.png", targets=deltas, visible=False)
    model.library.document["materials"][-1]["alphaMode"] = "OPAQUE"
