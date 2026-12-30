"""Fabrics share their seam vertices, body offsets, smoothing and trim coordinates."""

from types import SimpleNamespace

import numpy as np

import layers_drape
from dresses.shell import Shell, drape_pivots
from gltf import normals


PRINT, BAND, STITCH, LACE, PEARL = range(5)
SEQUIN = 6
ROLES = np.array([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0], [3, 1], [5, 0]], float)
ACCENT = len(ROLES)


def coordinates(index, points, tag, model):
    """Sweep the rainbow down the suit, reserving lavender for the hood and amber for the hooves."""
    detail = ROLES[index % len(ROLES)]
    glitter = detail[:, 0] == 5
    if glitter.any():
        y = points[glitter, 1]
        shoulder = model.joints["upperarm_r"][1]
        gradient = (shoulder + 0.065 - y) / (shoulder - 0.118)
        if tag == "Plush":
            gradient = 0.80 + 0.4 * (model.joints["head"][1] - y)
        if tag == "Gold":
            gradient = 0.11
        detail[glitter, 1] = np.clip(gradient, 0, 1)
    return detail


class Suit(Shell):
    def __init__(self):
        super().__init__()
        self.removable = []
        self.tail = None

    def headpiece(self, sew, *args):
        """Mark complete panels while keeping the original order of each garment's triangles."""
        first = len(self.faces)
        sew(*args)
        self.removable.extend(range(first, len(self.faces)))

    def save(self, model, number, tags=("", "Accent")):
        """Share outward-facing shading across colours, folds and the lace coordinates."""
        values = np.vstack(self.rows)
        positions, weights = values[:, :3], values[:, 15:]
        drape = layers_drape.motion(self, positions)
        if self.tail and drape is not None:
            drape[slice(*self.tail)] = 0
        targets = {key: values[:, 3*i:3*i+3] for i, key in enumerate(model.deltas, 1)}
        faces, trim = np.vstack(self.faces), np.vstack(self.trim)
        smooth = normals(positions, np.vstack(self.faces + 3 * self.outside))
        assert trim.max() < ACCENT * len(tags)
        if self.removable:
            panels = np.zeros(len(self.faces), dtype=bool)
            panels[self.removable] = True
            head = np.repeat(panels, [len(row) for row in self.faces])
        pieces = {}
        for dye, tag in enumerate(tags):
            selected = trim[:, 0] // ACCENT == dye
            vertices, masks = faces[selected], trim[selected] - dye * ACCENT
            assert np.all((0 <= masks) & (masks < len(ROLES)))
            index, mapped = np.unique(vertices * len(ROLES) + masks, return_inverse=True)
            ids = index // len(ROLES)
            points = positions[ids]
            uv = np.array([0.5, 1]) + points[:, :2] * [0.5, -0.43]
            if self.tail:
                first, end = self.tail
                uv[(ids >= first) & (ids < end)] = drape_pivots(model)
            corners = np.stack((vertices, mapped.reshape(-1, 3)), axis=-1)
            detail = coordinates(index, points, tag, model)
            sparse = number in range(2, 17) and 0 < np.count_nonzero(detail.any(axis=1)) < 0.5 * len(detail)
            mesh = SimpleNamespace(uv=uv, triangles=corners, uv_detail=detail, normals=smooth,
                                   sparse_detail=sparse)
            name = f"costume{tag}{number}"
            model.library.part(name, mesh, positions, weights, "fabrics.png", targets=targets,
                               visible=False, drape=drape)
            model.library.document["materials"][-1]["alphaMode"] = "OPAQUE"
            if self.removable:
                pieces[name] = number, head[selected]
        return pieces
