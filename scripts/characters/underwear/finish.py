"""Turn the hems back onto the cut skin and export opaque material regions."""

from types import SimpleNamespace

import numpy as np

from complexion import fade
from layers_mesh import boundary
from underwear.elastic import sew
from underwear.panels import CLOTH, LACE, LEGS, SKIN, STITCH


def back_ease(y, z, hip):
    """Follow the lower back of a separate top without moving the seat or side seams."""
    curve = fade(0.234, 0.157, y - hip) * fade(0.025, 0.098, y - hip)
    return 0.023 * curve * fade(0, 0.039, z)


def fit_back(piece, block):
    """Keep the back seam aligned with the trousers and the separate tops."""
    _, y, z = piece.points.T
    piece.values["backEase"] = np.column_stack((np.zeros((len(y), 2)), back_ease(y, z, block.hip)))


def prepare(piece, block, ease=0, lower=False, *, thickness=0.0013):
    """Apply thickness in metres before cutting so the lining shares every interpolated edge."""
    v = piece.values
    fit_back(piece, block)
    x, y, z = piece.points.T
    height = y - block.hip
    thickness = thickness + 0.001 * ease * fade(0, -0.19, height) * fade(0.024, 0.089, abs(x))
    if lower:
        inside = fade(0.025, 0, abs(x)) * fade(0.025, 0.009, abs(height + 0.101))
        thickness *= 1 - inside
        tuck = 0.14 * fade(-0.055, 0.020, height)
        v["underShirt"] = -np.column_stack((x, np.zeros_like(y), z + 0.035)) * tuck[:, None]
    v["outer"] = piece.points + thickness[:, None] * v["normal"]


def targets(piece, model):
    keys = (*model.deltas, "underShirt", "backEase", "underPoint",
            "bustSmall", "bustLarge", "bustFull", "bustLift", "bustClose", "bustWide")
    return {key: piece.values[key] for key in keys if key in piece.values}


def unit(vectors):
    return vectors / np.linalg.norm(vectors, axis=1)[:, None]


def skin(piece, model, name, material=SKIN, *, lining=False):
    """Keep the original ankle UVs, including when a loose cuff overlaps a separate leg cut."""
    if material == LEGS and piece.legs is not None:
        piece = piece.legs
    keep = piece.material >= CLOTH if lining else piece.material == material
    faces = piece.faces[keep]
    uv = piece.uv[keep]
    if not np.all((uv >= 0) & (uv <= 1)):
        raise ValueError(f"{name} has missing skin coordinates")
    uv, indices = np.unique(uv.reshape(-1, 2), axis=0, return_inverse=True)
    corners = np.stack((faces, indices.reshape(-1, 3)), axis=2)
    mesh = SimpleNamespace(uv=uv, triangles=corners, normals=unit(piece.values["normal"]),
                           secondary=np.zeros_like(piece.points[:, :2]))
    deltas = {key: data for key, data in targets(piece, model).items() if np.any(abs(data[faces]) > 1e-7)}
    model.library.part(name, mesh, piece.points, piece.values["weights"], f"layers-{model.gender}11.jpg",
                       colors=np.zeros_like(piece.points), targets=deltas, visible=False)


def rolled(block):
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
    return piece


def waist(block):
    skin(rolled(block), block.model, "waist", CLOTH)


def garment(piece, model, name, *, elastic=False, rings=None):
    """Build the facing from the cloth boundary to the exact positions on the skin and roll its elastics.
    A list of rings limits both to those edges, so that two parts can continue each other's cloth."""
    selected = piece.material >= 0
    faces = piece.faces[selected]
    edges = boundary(faces)
    if rings is not None:
        edges = edges[np.isin(edges[:, 0], np.concatenate(rings))]
    rim, inverse = np.unique(edges, return_inverse=True)
    a, b = edges.T
    c, d = inverse.reshape(-1, 2).T + len(piece.points)
    shell = np.vstack((faces, np.column_stack((b, a, c)), np.column_stack((b, c, d))))
    roles = np.append(piece.material[selected], np.full(2 * len(edges), STITCH))

    v = piece.values
    positions = np.vstack((v["outer"], piece.points[rim]))
    smooth = unit(np.vstack((v["normal"], v["normal"][rim])))
    if elastic:
        tubes, trim, points, turned, repeat = sew(piece, faces, len(positions), rings)
        shell, roles = np.vstack((shell, tubes)), np.append(roles, trim)
        positions, smooth = np.vstack((positions, points)), np.vstack((smooth, turned))

    def lined(data, key=None):
        rows = [data, data[rim]]
        return np.concatenate((*rows, repeat(data, key)) if elastic else rows)

    weights = lined(v["weights"])
    deltas = {key: lined(data, key) for key, data in targets(piece, model).items() if np.any(abs(data[faces]) > 1e-7)}
    lace = lined(v.get("lace", np.zeros(len(piece.points))))
    fabric_uv = lined(v["fabric_uv"]) if "fabric_uv" in v else None
    export(model, name, shell, roles, positions, weights, deltas, smooth, lace, fabric_uv=fabric_uv)


def export(model, name, faces, roles, points, weights, deltas, smooth, lace, *,
           pivots=None, fabric_uv=None, fringe=(), drape=None):
    """Keep each role constant per triangle and accept a cut's own grain coordinates in metres."""
    pairs = np.column_stack((faces.ravel(), np.repeat(roles, 3)))
    unique, corners = np.unique(pairs, axis=0, return_inverse=True)
    vertex, role = unique.T
    if fabric_uv is None:
        x, y, z = points[vertex].T
        uv = np.column_stack((0.13 * np.arctan2(x, -z - 0.035), -y))
    else:
        uv = fabric_uv[vertex]
    if pivots is not None:
        uv[role != 6] = pivots
    secondary = np.column_stack((role, np.where(role == LACE, lace[vertex], 0)))
    mesh = SimpleNamespace(uv=uv, triangles=np.stack((faces, corners.reshape(-1, 3)), axis=2),
                           uv_detail=secondary, normals=smooth)
    model.library.part(name, mesh, points, weights, "fabrics.png", targets=deltas, visible=False, drape=drape)
    model.library.document["materials"][-1]["alphaMode"] = "OPAQUE"
    if fringe:
        strands = np.zeros((len(points), 2))
        for index, (first, outward, profile) in enumerate(fringe, start=1):
            strands[first:first + len(profile), 0] = index * outward
            strands[first:first + len(profile), 1] = profile
        part, = model.library.document["meshes"][-1]["primitives"]
        part["attributes"]["_FRINGE"] = model.library.accessor(strands[vertex], sparse=True)
