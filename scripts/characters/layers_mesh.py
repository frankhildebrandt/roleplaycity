"""Small skinned patches with turned edges, in the same bind space as bake.py."""

from types import SimpleNamespace

import numpy as np

from features import proportions
from gltf import Wardrobe
from source import DATA, Garment, Mesh, shape_bust, skeleton, target


def boundary(faces):
    """Keep the original winding so each strip continues the fabric on its outer face."""
    edges = np.column_stack((faces.ravel(), np.roll(faces, -1, axis=1).ravel()))
    _, indices, counts = np.unique(np.sort(edges, axis=1), axis=0, return_index=True, return_counts=True)
    return edges[indices[counts == 1]]


def relax(values, faces, steps, ids=None):
    """Smooth the selected part of a surface while holding its neighbours fixed."""
    values = values.copy()
    if ids is None:
        ids = np.arange(len(values))
    i, j = faces.ravel(), np.roll(faces, -1, axis=1).ravel()
    count = np.bincount(i)[ids, None]
    for _ in range(steps):
        neighbours = np.zeros_like(values)
        np.add.at(neighbours, i, values[j])
        values[ids] = 0.5 * (values[ids] + neighbours[ids] / count)
    return values


class Patch:
    """Share the source skin weights and shape offsets across every new hem ring."""

    def __init__(self, faces, points, weights, shapes):
        self.ids, indices = np.unique(faces, return_inverse=True)
        self.faces = indices.reshape(-1, 3)
        self.points = points[self.ids]
        self.weights = weights[self.ids]
        self.shapes = {name: delta[self.ids] for name, delta in shapes.items()}
        self.uv = np.zeros((len(self.ids), 2))

    def extend(self, edges, profile):
        """Continue one or more closed loops and return the new boundary."""
        ids, local = np.unique(edges, return_inverse=True)
        local = local.reshape(-1, 2)
        assert np.array_equal(np.sort(local[:, 0]), np.arange(len(ids)))
        for points, uv in profile(self.points[ids], self.uv[ids], local):
            new = local + len(self.points)
            a, b = edges.T
            c, d = new.T
            self.faces = np.vstack((self.faces, np.column_stack((b, a, c)), np.column_stack((b, c, d))))
            self.points = np.vstack((self.points, points))
            self.uv = np.vstack((self.uv, uv))
            self.weights = np.vstack((self.weights, self.weights[ids]))
            for name, values in self.shapes.items():
                self.shapes[name] = np.vstack((values, values[ids]))
            edges = new
        return edges

    def close(self, edges):
        """Close a single turned-in edge with an opaque lining weighted to its own loop."""
        a, b = edges.T
        hub = np.full_like(a, len(self.points))
        self.faces = np.vstack((self.faces, np.column_stack((b, a, hub))))
        self.points = np.vstack((self.points, self.points[a].mean(axis=0)))
        self.uv = np.vstack((self.uv, self.uv[a].mean(axis=0)))
        self.weights = np.vstack((self.weights, self.weights[a].mean(axis=0)))
        for name, values in self.shapes.items():
            self.shapes[name] = np.vstack((values, values[a].mean(axis=0)))

    def export(self, model, name):
        """Store the fabric coordinates used by the procedural layer shader."""
        mesh = SimpleNamespace(uv=self.uv, triangles=np.stack((self.faces, self.faces), axis=2))
        shapes = {key: value for key, value in self.shapes.items() if np.any(abs(value) > 1e-7)}
        model.library.part(name, mesh, self.points, self.weights, "male_casualsuit05.jpg",
                           targets=shapes, visible=False)


class Model:
    """Rebuild the adult bind pose, including the hand spacing and shoe-based floor."""

    def __init__(self, gender, height):
        self.gender = gender
        self.body = body = Mesh(DATA / "3dobjs/base.obj", "body")
        self.source = body.positions
        self.faces = body.triangles[:, :, 0]
        self.exposed = np.zeros(len(self.faces), dtype=bool)
        self.adult = body.positions + target(f"macrodetails/caucasian-{gender}-young", len(body.positions))
        eyes = sorted(body.groups["joint-l-eye"] | body.groups["joint-r-eye"])
        self.shapes = proportions(gender, self.adult, self.adult[eyes].mean(axis=0))
        self.adult += 0.36 * target("mouth/mouth-angles-up", len(self.adult))
        for side in ("l", "r"):
            self.adult += 0.92 * target(f"hands/{side}-hand-fingers-distance-decr", len(self.adult))
        shoes = Garment("clothes/shoes03")
        fitted = shoes.fit(self.adult)
        self.floor = fitted[:, 1].min()
        self.scale = np.array([-1, 1, -1]) * height / (self.adult[:13380, 1].max() - self.floor)
        self.shoes = shoes.mesh
        self.shoes.positions = self.convert(fitted)
        self.points = self.convert(self.adult)
        if gender == "female":
            shape_bust(self.points, self.scale, sorted(body.groups["helper-tights"]))
        self.deltas = {name: delta * self.scale for name, delta in self.shapes.items()}
        eyes = self.convert(Garment("eyes/high-poly").fit(self.adult))
        joints, self.weights = skeleton(body, self.points, eyes)
        self.joints = {name: point for name, (_, point) in joints.items()}
        self.library = Wardrobe(joints)

    def convert(self, points):
        return (points - [0, self.floor, 0]) * self.scale

    def skin(self, name, visible, points, smooth, *, weights=None, **extra):
        """Keep OBJ position and texture indices paired per corner, including both sides of each seam."""
        self.exposed |= visible
        mesh = SimpleNamespace(triangles=self.body.triangles[visible], uv=self.body.uv,
                               normals=smooth, secondary=np.zeros_like(points[:, :2]))
        ids = np.unique(self.faces[visible])
        shapes = {key: delta for key, delta in (self.deltas | extra).items() if np.any(abs(delta[ids]) > 1e-7)}
        if weights is None:
            weights = self.weights
        self.library.part(name, mesh, points, weights, f"layers-{self.gender}11.jpg",
                          colors=np.zeros_like(points), targets=shapes, visible=False)
