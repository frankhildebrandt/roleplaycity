"""Check the shipped café settings without a renderer or a modelling environment."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from building_surfaces import ROOT, layers, triangles
from objects.glb import Source

SETTINGS = ("cappuccino", "linde_tasse_leer", "linde_serviette", "linde_kruemel",
            "linde_untersetzer", "linde_wasserglas", "linde_tablett", "bistrotisch", "blumenvase", "tulpen")


def model(name):
    return Source((ROOT / "assets/objects" / name / "model.glb").read_bytes())


def pixels(source, texture):
    image = source.doc["images"][source.doc["textures"][texture["index"]]["source"]]
    return np.asarray(Image.open(BytesIO(source.view(image["bufferView"]))))


def samples(source, part, texture):
    """Sample the finish at actual triangle centroids to catch misplaced UV islands."""
    image = pixels(source, texture)
    coords = np.array(source.read(part["attributes"]["TEXCOORD_0"], "TEXCOORD_0"))
    faces = np.array(source.read(part["indices"], "indices")).reshape(-1, 3)
    x, y = ((coords[faces].mean(axis=1) % 1 * image.shape[1::-1]).astype(int)).T
    return image[y, x].T / 255


def piercing(edges, faces):
    """Reject edges crossing a triangle interior, allowing a resting foot and shared vertices."""
    a, b, c = faces.transpose(1, 0, 2)
    normal = np.cross(b - a, c - a)
    normal /= np.linalg.norm(normal, axis=1, keepdims=True)
    height = (normal * a).sum(axis=1)
    for edge in edges:
        p, q = edge.reshape(2, 3)
        start, end = normal @ p - height, normal @ q - height
        cuts = ((start < -1e-8) & (end > 1e-8)) | ((start > 1e-8) & (end < -1e-8))
        if not cuts.any():
            continue
        t = start[cuts] / (start[cuts] - end[cuts])
        points = p + t[:, None] * (q - p)
        tri = faces[cuts]
        side = np.cross(np.roll(tri, -1, axis=1) - tri, points[:, None] - tri)
        if ((side * normal[cuts, None]).sum(axis=2) > 1e-12).all(axis=1).any():
            return True
    return False


class Breakfast(unittest.TestCase):
    def test_oriented_and_grounded(self):
        for name in SETTINGS:
            asset = model(name)
            self.assertEqual(len(asset.doc["meshes"]), 3)
            previous = float("inf")
            for lod, mesh in enumerate(asset.doc["meshes"]):
                with self.subTest(name=name, lod=lod):
                    part, = mesh["primitives"]
                    faces = triangles(name, lod)
                    self.assertLess(len(faces), previous)
                    previous = len(faces)
                    self.assertAlmostEqual(faces[:, :, 1].min(), 0)
                    normals = np.array(asset.read(part["attributes"]["NORMAL"], "NORMAL"))
                    indices = np.array(asset.read(part["indices"], "indices")).reshape(-1, 3)
                    a, b, c = faces.transpose(1, 0, 2)
                    outward = np.cross(b - a, c - a)
                    self.assertTrue(((outward[:, None] * normals[indices]).sum(axis=2) > 0).all())
                    edges = np.stack((faces, np.roll(faces, -1, axis=1)), axis=2).reshape(-1, 6)
                    self.assertFalse(piercing(edges, faces))
                    if name == "tulpen":
                        self.assertTrue(asset.doc["materials"][part["material"]]["doubleSided"])
                        continue
                    directed, counts = np.unique(edges.round(7), axis=0, return_counts=True)
                    self.assertTrue((counts == 1).all())
                    self.assertEqual(set(map(tuple, directed)), set(map(tuple, np.roll(directed, 3, axis=1))))

    def test_supports_and_contents(self):
        top = {
            "bistrotisch": (0.001, 0.779, 0.21), "tresenmodul": (0.16, 1.08, 0.22),
            "linde_tablett": (0.077, 0.009, 0.009), "linde_untersetzer": (0.014, 0.004, -0.012),
            "cappuccino": (0.005, 0.101, 0.012), "linde_tasse_leer": (-0.008, 0.031, -0.003),
            "linde_wasserglas": (0.005, 0.031, 0.012),
        }
        for name, point in top.items():
            for lod in range(3):
                with self.subTest(name=name, lod=lod):
                    self.assertEqual(layers(name, lod, "+y", point), 1)
                    x, y, z = point
                    self.assertEqual(layers(name, lod, "+y", (x, y + 0.05, z), 0.0499), 0)

    def test_material_response(self):
        for name in ("cappuccino", "linde_tasse_leer", "linde_tablett", "linde_wasserglas", "linde_untersetzer"):
            asset = model(name)
            for lod, mesh in enumerate(asset.doc["meshes"]):
                with self.subTest(name=name, lod=lod):
                    part, = mesh["primitives"]
                    material = asset.doc["materials"][part["material"]]
                    pbr = material["pbrMetallicRoughness"]
                    if name == "linde_wasserglas":
                        self.assertLess(pbr["roughnessFactor"], 0.25)
                        continue
                    texture = pbr["metallicRoughnessTexture"]
                    self.assertEqual(material["occlusionTexture"]["index"], texture["index"])
                    _, rough, metal = samples(asset, part, texture)
                    self.assertGreater(np.ptp(rough) * pbr.get("roughnessFactor", 1), 0.25)
                    if name == "linde_tablett" or (name == "cappuccino" and lod == 0):
                        self.assertGreater(metal.max() * pbr["metallicFactor"], 0.65)
                    if name == "linde_tablett":
                        self.assertIn("normalTexture", material)


if __name__ == "__main__":
    unittest.main()
