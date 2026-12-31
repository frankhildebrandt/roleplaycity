"""Measure the installed sofa meshes in game coordinates, including the Klint colourway."""

import sys
import unittest
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image, ImageColor

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from objects.geometry import surface
from objects.glb import Source

SOFAS = {
    "eigenheim_samtsofa": (.425, ("#9a413b", "#f2c67e")),
    "eigenheim_leinensofa": (.812, ("#22747b", "#f2c67e")),
    "klint_wohn_leinensofa": (.812, ("#666b50", "#8a5033")),
}


def solids(vertices, indices):
    """Join triangles across UV splits without relying on colour, material or export order."""
    points, groups = np.unique(vertices, axis=0, return_inverse=True)
    triangles = np.reshape(indices, (-1, 3))
    faces = groups[triangles]
    labels = np.arange(len(points))
    for a, b, c in faces:
        for i in (b, c):
            if labels[a] != labels[i]:
                labels[labels == labels[i]] = labels[a]
    for label in np.unique(labels):
        yield triangles[labels[faces[:, 0]] == label]


def corners(source, mesh):
    """Find each pillow and its UV island by height, independently of the atlas layout."""
    part, = mesh["primitives"]
    vertices, indices = surface(source, part)
    positions = np.array(vertices)
    uv = np.array(source.read(part["attributes"]["TEXCOORD_0"], "TEXCOORD_0"))
    pieces = list(solids(vertices, indices))
    for side in (-1, 1):
        end = [f for f in pieces if (side*positions[f, 0]).min() > 0]
        pillow, = [f for f in end if .80 < positions[f, 1].max() < .94]
        yield side, positions[pillow], uv[pillow].reshape(-1, 2), [positions[f] for f in end]


def depth(points, support):
    """A positive depth puts a vertex inside every face of the convex supporting pad."""
    a, b, c = support.transpose(1, 0, 2)
    normals = np.cross(b-a, c-a)
    normals /= np.linalg.norm(normals, axis=1, keepdims=True)
    return ((normals*a).sum(axis=1) - points @ normals.T).min(axis=1)


def model(name):
    return Source((ROOT / "assets/objects" / name / "model.glb").read_bytes())


def pixels(source, info):
    index = source.doc["textures"][info["index"]]["source"]
    image = source.doc["images"][index]
    with Image.open(BytesIO(source.view(image["bufferView"]))) as png:
        if (png.format, png.mode) != ("PNG", "RGB"):
            raise ValueError("Expected an RGB PNG")
        return np.array(png)


class Sofas(unittest.TestCase):
    def cover_samples(self, pillow):
        """Check the closed seam and sample corners, edge midpoints and triangle centres."""
        points, ids = np.unique(pillow.reshape(-1, 3), axis=0, return_inverse=True)
        faces = ids.reshape(-1, 3)
        edges = np.stack((faces, np.roll(faces, 1, axis=1)), axis=-1).reshape(-1, 2)
        self.assertEqual(len(np.unique(edges, axis=0)), len(edges))
        _, counts = np.unique(np.sort(edges, axis=1), axis=0, return_counts=True)
        self.assertTrue((counts == 2).all(), "Open seam or non-manifold edge")
        return np.vstack((points, points[edges].mean(axis=1), pillow.mean(axis=1)))

    def test_support(self):
        for name, (anchor, _) in SOFAS.items():
            source = model(name)
            for mesh in source.doc["meshes"][:2]:
                for side, pillow, _, end in corners(source, mesh):
                    with self.subTest(asset=name, lod=mesh["name"], side=side):
                        seat, = [p for p in end if abs(p[:, :, 1].max()-.471) < 1e-5]
                        arm, = [p for p in end if abs(p[:, :, 1].max()-.641) < 1e-5]
                        back, = [p for p in end if p[:, :, 1].max() > .94]
                        points = self.cover_samples(pillow)
                        for label, pad in (("seat", seat), ("back", back), ("arm", arm)):
                            reach = depth(points, pad).max()
                            self.assertGreater(reach, 0, f"{label} gap {-1000*reach:.2f} mm")
                            self.assertLess(reach, .006, f"{label} compression {1000*reach:.2f} mm")
                        for cap in (p for p in end if abs(p[:, :, 1].max()-.662) < 1e-5):
                            self.assertLess(depth(points, cap).max(), 0, "Pillow cuts through wood")
                        self.assertLess((side*points[:, 0]).max(), (side*arm[:, :, 0]).max())
                        radius = np.hypot(side*points[:, 0]-anchor, points[:, 2]-.097)
                        self.assertGreater(radius.min(), .32, "Pillow crowds seat anchor")

    def test_surfaces(self):
        for name in SOFAS:
            source = model(name)
            self.assertEqual([m["name"] for m in source.doc["meshes"]], ["LOD0", "LOD1", "LOD2"])
            for lod, mesh in enumerate(source.doc["meshes"]):
                with self.subTest(asset=name, lod=lod):
                    part, = mesh["primitives"]
                    vertices, raw = surface(source, part)
                    faces = np.reshape(raw, (-1, 3))
                    self.assertLessEqual(len(faces), (3000, 300, 100)[lod])
                    attrs = part["attributes"]
                    uv = np.array(source.read(attrs["TEXCOORD_0"], "TEXCOORD_0"))
                    self.assertTrue(((uv > 0) & (uv < 1)).all())
                    a, b, c = uv[faces.T]
                    self.assertTrue((abs(np.linalg.det(np.stack((b-a, c-a), axis=1))) > 1e-10).all())
                    normals = np.array(source.read(attrs["NORMAL"], "NORMAL"))
                    np.testing.assert_allclose(np.linalg.norm(normals, axis=1), 1, atol=1e-5)
                    a, b, c = np.array(vertices)[faces.T]
                    winding = np.cross(b-a, c-a)
                    self.assertTrue(((winding[:, None, :]*normals[faces]).sum(axis=2) > 0).all())

    def test_material(self):
        for name, (_, dyes) in SOFAS.items():
            with self.subTest(asset=name):
                source = model(name)
                material, = source.doc["materials"]
                pbr = material["pbrMetallicRoughness"]
                self.assertEqual(len(source.doc["images"]), 3)
                self.assertEqual(pbr["metallicRoughnessTexture"]["index"], material["occlusionTexture"]["index"])
                colour = pixels(source, pbr["baseColorTexture"])
                finish = pixels(source, pbr["metallicRoughnessTexture"])
                relief = pixels(source, material["normalTexture"])
                self.assertEqual(colour.shape, finish.shape)
                self.assertEqual(colour.shape, relief.shape)
                self.assertTrue((finish[..., 2] == 0).all())
                np.testing.assert_allclose(np.linalg.norm(relief/127.5-1, axis=2), 1, atol=.007)
                for mesh in source.doc["meshes"][:2]:
                    for (_, _, uv, _), dye in zip(corners(source, mesh), dyes, strict=True):
                        x, y = np.rint(uv*colour.shape[1::-1]).astype(int).T
                        area = np.s_[y.min():y.max(), x.min():x.max()]
                        mean = colour[area].mean((0, 1))
                        np.testing.assert_allclose(mean, ImageColor.getrgb(dye), atol=2)
                        self.assertGreater(np.ptp(finish[area][..., 1]), 10)
                        self.assertGreater(relief[area][..., :2].std(), 2)


if __name__ == "__main__":
    unittest.main()
