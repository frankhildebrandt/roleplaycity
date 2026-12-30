"""Sewn panels, each vertex carrying the same position, four body offsets and bone weights."""

from types import SimpleNamespace

import numpy as np

import layers_drape
from gltf import normals

from layers_mesh import boundary
from layers_sport import stitch


def loops(faces):
    """Trace each opening once, following the original winding."""
    edges = boundary(faces)
    following = dict(edges)
    assert len(following) == len(edges), "Branch in a cut edge"
    while following:
        point = next(iter(following))
        ring = []
        while point in following:
            ring.append(point)
            point = following.pop(point)
        assert point == ring[0]
        yield np.array(ring)


def strip(start, end, closed=True):
    """Join two ordered rows, wrapping the last quad on a closed loop."""
    a, b = start, np.roll(start, -1)
    c, d = end, np.roll(end, -1)
    quads = np.column_stack((a, b, c, b, d, c))
    return (quads if closed else quads[:-1]).reshape(-1, 3)


def unit(direction):
    return direction / np.maximum(1e-10, np.linalg.norm(direction, axis=-1, keepdims=True))


def packed(points, deltas, weights):
    return np.column_stack((points, *deltas.values(), weights))


def drape_pivots(model):
    """Store the negated hip and knee heights in UV0. The pose shader hangs every skirt from them."""
    joints = list(model.joints)
    assert joints[0] == "pelvis"
    for first, side in ((10, "l"), (18, "r")):
        assert joints[first:first + 3] == [f"{bone}_{side}" for bone in ("thigh", "calf", "foot")]
    return -model.joints["thigh_r"][1], -model.joints["calf_r"][1]


class Shell:
    """Share geometry across UV boundaries so trim inherits the exact surface normals and motion."""

    def __init__(self):
        self.rows = []
        self.count = 0
        self.faces = []
        self.trim = []
        self.outside = []
        self.fall = None
        self.flounces = []
        self.bindings = []
        self.lap_hem = None
        self.source = self

    def add(self, values):
        start = self.count
        self.rows.append(values)
        self.count += len(values)
        return np.arange(start, self.count)

    def panel(self, faces, trim=0):
        self.faces.append(faces)
        self.trim.append(np.broadcast_to(trim, faces.shape))

    def band(self, start, end, trim=0, closed=True):
        """Keep the lace coordinate at one near the seam and zero at its free edge."""
        faces = strip(start, end, closed)
        if trim == 3:
            trim = np.where(np.isin(faces, start), 5, 3)
        self.panel(faces, trim)

    def sew(self, start, end):
        """Join unequal rings along their shortest sequence of connecting edges."""
        points = np.vstack(self.rows)[:, :3]
        self.panel(np.array(list(stitch(points, start, end))))

    def facing(self, rows, trims, inside, closed=True):
        """Turn a raised binding under the fabric. Close both ends of a short facing."""
        rims = [self.add(row) for row in rows]
        inner = self.add(inside)
        for a, b, trim in zip(rims, rims[1:], trims):
            self.band(a, b, trim, closed)
            self.outside.append(self.faces[-1])
            if not closed:
                self.panel(np.array([[inner[0], a[0], b[0]], [inner[-1], b[-1], a[-1]]]), trim)
        self.band(rims[-1], inner, trims[-1], closed)
        self.band(inner, rims[0], trims[0], closed)
        return (*rims, inner)

    def detach(self, start):
        """Move the panels from the given index on into a part of its own. It keeps the rows and the fall
        of the cloth it is pinned to."""
        part = Shell()
        part.source = self
        part.rows = self.rows
        part.faces, part.trim = self.faces[start:], self.trim[start:]
        part.outside = [faces for faces in self.outside if any(faces is panel for panel in part.faces)]
        self.outside = [faces for faces in self.outside if not any(faces is panel for panel in part.faces)]
        del self.faces[start:], self.trim[start:]
        return part

    def export(self, model, name, *, draped=False, sparse_detail=False, **fit):
        """Weight the outer faces more strongly so the hidden folds cannot darken a flat patch.
        Sparse detail stores only the trimmed corners wherever they are the minority."""
        values = np.vstack(self.rows)
        positions, weights = values[:, :3], values[:, 15:]
        targets = {key: values[:, 3*i:3*i+3] for i, key in enumerate(model.deltas, 1)}
        targets.update(fit)
        corners = np.stack((np.vstack(self.faces), np.vstack(self.trim)), axis=2)
        detail = np.array([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0], [3, 1], [6, 0], [7, 0], [8, 0]])
        anchors = np.zeros_like(detail, dtype=float)
        if draped:
            anchors[:] = drape_pivots(model)
        if self.lap_hem is not None:
            assert draped and -anchors[0, 1] < self.lap_hem < -anchors[0, 0]
            assert not np.isin(corners[:, :, 1], (3, 5)).any(), "Lace already uses UV1.y"
            detail = detail.astype(float)
            detail[:, 1] = anchors[0, 0] + self.lap_hem
        smoothing = np.vstack(self.faces + 3 * self.outside)
        trimmed = np.unique(corners.reshape(-1, 2), axis=0)[:, 1] > 0
        mesh = SimpleNamespace(triangles=corners, uv=anchors, uv_detail=detail,
                               sparse_detail=sparse_detail and trimmed.mean() < 0.5,
                               normals=normals(positions, smoothing))
        model.library.part(name, mesh, positions, weights, "fabrics.png", targets=targets, visible=False,
                           drape=layers_drape.motion(self.source, positions))
        model.library.document["materials"][-1]["alphaMode"] = "OPAQUE"
        normal_targets(model.library, mesh, positions, targets, smoothing)


def normal_targets(library, mesh, positions, targets, smoothing):
    """Store sparse changes where a body morph turns a fabric normal by at least three degrees."""
    vertices = np.unique(mesh.triangles.reshape(-1, 2), axis=0)[:, 0]
    primitive, = library.document["meshes"][-1]["primitives"]
    tolerance = 2 * np.sin(np.deg2rad(3) / 2)
    for target, delta in zip(primitive["targets"], targets.values(), strict=True):
        change = normals(positions + delta, smoothing) - mesh.normals
        change[np.linalg.norm(change, axis=1) < tolerance] = 0
        if change.any():
            target["NORMAL"] = library.accessor(change[vertices], sparse=True)
