"""Offline checks for regenerated sources, shipping meshes and static collision."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ASSETS, ROOT, assemble
from houses import HOUSES
from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert

MODELS = ROOT / "assets/objects"


class Salon(unittest.TestCase):
    def test_import(self):
        for name, recipe in ASSETS.items():
            with self.subTest(asset=name):
                asset = convert(assemble(recipe))
                self.assertEqual(asset.manifest(), (MODELS / name / "manifest.lua").read_text())
                self.assertEqual(asset.approximated, 0)
                self.assertEqual(asset.textures, 1)
                self.assertAlmostEqual(asset.bounds["y"] - asset.bounds["h"]/2, 0, delta=.002)
                loose = name.endswith(("_teppich", "_tuete", "_kartenleser", "_bueste"))
                self.assertEqual(bool(asset.colliders), not loose)
                near, middle, far = [level["triangles"] for level in asset.levels]
                self.assertTrue(6500 >= near > middle > far > 0)
                self.assertTrue(all(level["batches"] == 1 for level in asset.levels))

    def test_shipping_meshes(self):
        for name in ASSETS:
            with self.subTest(asset=name):
                source = Source((MODELS / name / "model.glb").read_bytes())
                meshes = source.doc["meshes"]
                self.assertEqual([mesh["name"] for mesh in meshes], ["LOD0", "LOD1", "LOD2"])
                image, = source.doc["images"]
                with Image.open(BytesIO(source.view(image["bufferView"]))) as png:
                    self.assertEqual(png.format, "PNG")
                    self.assertEqual(png.mode, "RGB")
                    self.assertLessEqual(max(png.size), 1024)
                    png.verify()
                for mesh in meshes:
                    primitive, = mesh["primitives"]
                    attrs = primitive["attributes"]
                    points, indices = surface(source, primitive)
                    uv = np.array(source.read(attrs["TEXCOORD_0"], "TEXCOORD_0"))
                    self.assertTrue(np.all((uv > 0) & (uv < 1)))
                    normals = np.array(source.read(attrs["NORMAL"], "NORMAL"))
                    faces = np.array(indices).reshape(-1, 3)
                    a, b, c = np.array(points)[faces.T]
                    cross = np.cross(b-a, c-a)
                    self.assertTrue(np.all(np.linalg.norm(cross, axis=1) > 1e-10))
                    self.assertTrue(np.all((cross * normals[faces].sum(axis=1)).sum(axis=1) > 0))

    def test_price_bands(self):
        previous = 0
        for shop in HOUSES:
            prices = [offer[-1] for offer in (*shop.rails, shop.shelves, shop.table, shop.window)]
            self.assertGreater(min(prices), previous)
            previous = max(prices)


if __name__ == "__main__":
    unittest.main()
