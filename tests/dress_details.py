"""Check the fabric roles and lace borders of dresses."""

import numpy as np

import tattoo_layers  # noqa: F401
from layers_mesh import boundary

LACE = {5, 8, 15, 17, 19, 23}


def lace_rings(faces, across):
    """A single lace border has one closed attachment edge and one closed free edge."""
    edges = boundary(faces)
    assert np.all(across[edges[:, 0]] == across[edges[:, 1]])
    for level in (0, 1):
        ring = edges[across[edges[:, 0]] == level]
        assert len(ring) >= 40
        following = dict(ring)
        first = current = ring[0, 0]
        for _ in ring:
            current = following.pop(current)
        assert first == current and not following


def details(library, number, part):
    """Keep the shader's integer roles constant per face, even along shared edges."""
    item = library.meshes[f"dress{number}"]
    assert set(item["extras"]["targetNames"]) == {"build-decr", "build-incr", "fitness-decr", "fitness-incr"}
    primitive, = item["primitives"]
    attrs = primitive["attributes"]
    assert part.texture == "fabrics.png"
    normals = library.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.allclose(np.linalg.norm(normals, axis=1), 1)
    role, across = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert 0 in role and 7 in role and set(role) <= {0, 1, 2, 3, 4, 7}
    assert (np.ptp(role[part.faces], axis=1) == 0).all()
    assert np.all(part.uv[:, 0] < -0.75) and np.all(part.uv[:, 1] < -0.4)
    turn = part.points[part.faces[role[part.faces[:, 0]] == 7]]
    assert np.ptp(turn[:, :, 0], axis=1).max() < 0.11, "Hem spans the legs"
    assert set(across) <= {0, 1} and not across[role != 3].any()
    assert (3 in role) == (number in LACE)
    if number in LACE:
        lace_rings(part.faces[role[part.faces[:, 0]] == 3], across)
    return set(role)
