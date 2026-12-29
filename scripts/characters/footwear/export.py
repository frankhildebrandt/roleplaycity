"""Export mirrored pairs in one material pass, including the raised foot posture."""

from types import SimpleNamespace

import numpy as np

from gltf import normals

from .overknees_parts.fitting import inside_trousers
from .rig import calf_shapes, tucked


def pair(posture, cut):
    """Keep hardware in the same primitive as the upper and give each face a single role."""
    fit, shoe = posture.fit, posture.shoe
    positions, indices, roles = [], [], []
    start = 0
    for role, points, faces in shoe.patches:
        positions.append(points)
        indices.append(start + faces)
        roles.append(np.full(len(points), role))
        start += len(points)
    local = np.vstack(positions)
    faces = np.vstack(indices)
    if local[:, 1].min() < -0.001:
        raise ValueError(f"Shoe {cut} crosses the floor")
    points = np.vstack((fit.world(local, -1), fit.world(local, 1)))
    points, influence = posture.bind(points)
    faces = np.vstack((faces, faces[:, ::-1] + start))
    triangles = np.stack((faces, faces), axis=2)
    x, y, z = local.T
    metric = np.c_[z + 0.4 * x, y - 0.23 * x] / 1000
    detail = np.c_[np.concatenate(roles), np.ones(start)]
    mesh = SimpleNamespace(triangles=triangles, normals=normals(points, faces),
                           uv=np.tile(metric, (2, 1)), secondary=np.tile(detail, (2, 1)))
    if shoe.overknee:
        targets = calf_shapes(fit, points, limit=0.85)
        tuck = inside_trousers(fit, points)
    else:
        targets = calf_shapes(fit, points)
        tuck = tucked(fit, points, shoe.open and not shoe.shaft)
    if np.any(abs(tuck) > 1e-7):
        targets["tucked"] = tuck
    library = fit.model.library
    library.part(f"shoe{cut}", mesh, points, influence, "fabrics.png",
                 targets=targets, visible=False)
    library.document["materials"][-1]["alphaMode"] = "OPAQUE"
