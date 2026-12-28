"""Exposed skin and sewn sock toes, using the original leg seam and skin atlas."""

from types import SimpleNamespace

import numpy as np

from complexion import fade
from gltf import normals
from layers_feet import sock_cuff, toe_cap
from layers_mesh import Patch, boundary

from .rig import tucked, weights


def ankles(fit, source):
    """Recess the cropped lower edge inside the closed quarters."""
    local = fit.local(source)
    x, y, z = local.T
    amount = 0.52 * fade(137, 64, y)
    x += (3 - x) * amount
    z += (63 - z) * amount
    points = source.copy()
    low = amount > 0
    points[low] = fit.world(local[low], np.sign(source[low, 0]))
    return points


def sock(fit, name, mask, smooth, shoe):
    """Continue the common metatarsal ring into one rounded cloth cap on open cuts."""
    model = fit.model
    faces = model.faces[mask]
    if shoe:
        faces = faces[model.source[faces, 2].mean(axis=1) < 0.978]
    piece = Patch(faces, model.points + 0.0018 * smooth, model.weights, model.deltas)
    if shoe:
        toe_cap(piece, model)
    edges = boundary(piece.faces)
    top = edges[piece.points[edges[:, 0], 1] > 0.175]
    assert len(top) == 40
    piece.uv[:, 1] = piece.points[:, 1] - 0.2
    piece.uv[top, 1] = 0
    piece.extend(top, sock_cuff)
    piece.uv[:, 0] = piece.points[:, 2] - model.joints["ball_r"][2]
    points = fit.skin(shoe, piece.points) if shoe else ankles(fit, piece.points)
    fabric = SimpleNamespace(uv=piece.uv, triangles=np.stack((piece.faces, piece.faces), axis=2),
                             normals=normals(points, piece.faces))
    piece.shapes["tucked"] = tucked(fit, points, name != "shoeShins")
    active = {key: value for key, value in piece.shapes.items() if np.any(abs(value) > 1e-7)}
    influence = weights(fit, points, shoe.heel if shoe else 0, piece.weights)
    model.library.part(name + "Sock", fabric, points, influence, "male_casualsuit05.jpg",
                       targets=active, visible=False)


def feet(fit, name, shoe=None):
    """Preserve both UV indices, the blend weights and original normals at the shin."""
    model = fit.model
    mask = fit.mask.copy()
    if not shoe:
        local = fit.local(model.points)[model.faces].mean(axis=1)
        mask &= (local[:, 1] > (121 if name == "shoeShins" else 60)) & (local[:, 2] < 141)
    points = fit.skin(shoe) if shoe else ankles(fit, model.points)
    smooth = normals(model.points, model.faces)
    adjusted = normals(points, model.faces)
    high = model.points[:, 1] > 0.175
    adjusted[high] = smooth[high]
    tuck = np.zeros_like(points)
    tuck[fit.ids] = tucked(fit, points[fit.ids], name != "shoeShins")
    influence = weights(fit, points, shoe.heel if shoe else 0, model.weights)
    model.skin(name, mask, points, adjusted, weights=influence, tucked=tuck)
    sock(fit, name, mask, smooth, shoe)
