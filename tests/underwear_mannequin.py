"""Verify the solid mannequin and its tattoo UVs using GLB data alone, without a renderer."""

import numpy as np

from tattoo_layers import Part, joined
from source import DATA, Mesh


class Mannequin(Part):
    """Read an untextured primitive and build the same seam keys as the regular tattoo parts."""

    def __init__(self, library):
        primitive, = library.meshes["torso17"]["primitives"]
        material = library.doc["materials"][primitive["material"]]
        assert material["alphaMode"] == "OPAQUE"
        assert material["pbrMetallicRoughness"] == {"baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0}
        attrs = primitive["attributes"]
        assert set(attrs) == {"POSITION", "NORMAL", "TEXCOORD_0", "JOINTS_0", "WEIGHTS_0"}
        self.points, self.faces, targets = library.garment("torso17")
        self.uv = library.read(attrs["TEXCOORD_0"]).reshape(-1, 2)
        self.normal = library.read(attrs["NORMAL"]).reshape(-1, 3)
        joints = library.read(attrs["JOINTS_0"]).reshape(-1, 4)
        weights = library.read(attrs["WEIGHTS_0"]).reshape(-1, 4)
        assert joints.max() < len(library.joints) and np.allclose(weights.sum(axis=1), 1)
        self.offsets = [targets[k] for k in ("build-decr", "build-incr", "fitness-decr", "fitness-incr")]
        self.keys = np.column_stack((self.points, joints, weights, *self.offsets))

    def atlas(self, arms, waists):
        """Check seam duplicates and the winding of every original tattoo triangle."""
        assert joined(self, arms) == 58
        assert all(joined(self, waist) == 59 for waist in waists)
        assert np.all((self.uv >= 0) & (self.uv <= 1))
        a, b, c = self.corners().transpose(1, 0, 2)
        area = (b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (c[:, 0] - a[:, 0]) * (b[:, 1] - a[:, 1])
        assert (area < 0).all()
        path = DATA / "3dobjs/base.obj"
        if path.exists():
            mesh = Mesh(path, "body")
            original = mesh.uv[mesh.triangles[:, :, 1]].astype("<f4")
            assert {face.tobytes() for face in self.corners()} <= {face.tobytes() for face in original}

    def profile(self, shoulder):
        """Require one continuous convex surface and no local depth detail in any body morph."""
        assert np.allclose(np.linalg.norm(self.normal, axis=1), 1)
        a, b, c = self.points[self.faces].transpose(1, 0, 2)
        normal = np.cross(b - a, c - a)
        assert (np.sum(normal * self.normal[self.faces].mean(axis=1), axis=1) > 0).all()
        x, y, z = self.points.T
        y = y - shoulder + 0.130
        front = (abs(x) < 0.095) & (abs(y) < 0.040) & (z < -0.130)
        assert front.sum() > 60
        assert np.ptp(z[front] - 1.4 * (x[front]**2 + y[front]**2)) < 1e-6
        assert all(np.ptp(delta[front, 2]) < 1e-7 for delta in self.offsets)
