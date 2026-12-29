"""Keep the five articulated fingers, with either full coverage or individual open hems."""

from types import SimpleNamespace

import numpy as np

from dresses.shell import loops, unit
from underwear.finish import garment
from underwear.panels import BAND, Panels, SKIN


def fitted(arm):
    """Remove the sports cuff where a separately cut sleeve will overlap the wrist."""
    model = arm.model
    source = model.gloves
    keep = (source.points[:, 0] * arm.sign > 0) & (source.uv[:, 1] >= -0.0301)
    faces = source.faces[keep[source.faces].all(axis=1)]
    values = dict(points=source.points, weights=source.weights, fabric_uv=source.uv, **source.deltas)
    block = SimpleNamespace(library=model.library, deltas=source.deltas)
    return Panels(faces, source.uv[faces], values), block


def glove(arm):
    """Reuse the split glove for the full fabric hand and the untouched opposite classic glove."""
    model = arm.model
    source = model.gloves
    faces = source.faces[(source.points[source.faces, 0] * arm.sign > 0).all(axis=1)]
    ids, index = np.unique(faces, return_inverse=True)
    index = index.reshape(-1, 3)
    mesh = SimpleNamespace(uv=source.uv[ids], normals=source.normals[ids], secondary=np.zeros((len(ids), 2)),
                           triangles=np.stack((index, index), axis=2))
    targets = {k: delta[ids] for k, delta in source.deltas.items()}
    library = model.library
    library.part("armGlove" + arm.side, mesh, source.points[ids], source.weights[ids],
                 "male_casualsuit05.jpg", targets=targets, visible=False)
    part, = library.document["meshes"][-1]["primitives"]
    for key, target in zip(targets, part["targets"], strict=True):
        target["NORMAL"] = library.accessor(source.turns[key][ids], sparse=True)
    return faces


def open_fingers(piece, joints):
    """Cut through the proximal phalanges. The thumb starts one joint further into the palm."""
    reach = np.zeros(len(joints))
    for i, joint in enumerate(joints):
        if joint.startswith(("thumb", "index", "middle", "ring", "pinky")):
            reach[i] = int(joint.split("_")[1]) - joint.startswith("thumb")
    v = piece.values
    v["end"] = (1.14 - v["weights"] @ reach) * 32
    piece.cut(v["end"], SKIN)
    piece.binding(v["end"], 3.8, BAND)
    assert len(list(loops(piece.faces[piece.material >= 0]))) == 6


def fingerless(arm, faces):
    """Keep the original turned wrist and close each opening onto the hand."""
    model = arm.model
    source = model.gloves
    values = dict(points=source.points, normal=source.normals, weights=source.weights, **source.deltas)
    piece = Panels(faces, source.uv[faces], values)
    open_fingers(piece, model.joints)
    v = piece.values
    v["outer"] = piece.points.copy()
    piece.points[:] -= 0.004 * unit(v["normal"])
    garment(piece, SimpleNamespace(library=model.library, deltas=source.deltas), "armOpen" + arm.side)
