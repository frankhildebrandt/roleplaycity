"""Rebuild the source meshes in memory and verify the actual market GLBs."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ASSETS, PREFIX, ROOT
from atlas import Atlas
from form import Model
from export import assemble
from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert

MODELS = ROOT / "assets/objects"
ACCESSORIES = {"einkauf", "kartenleser", "siebtraeger", "terminal", "kasse_1", "kasse_2", "kasse_3", "kasse_4"}


class Market(unittest.TestCase):
    def test_print_orientation(self):
        canvas = Model(0)
        images = [Image.new("RGB", size) for size in [(5, 9), (12, 4), (7, 7)]]
        for image in images:
            for x in range(image.width):
                for y in range(image.height):
                    image.putpixel((x, y), (x, y, image.width))
            canvas.panel(image, (0, 0, 0), 1, 1)
        atlas = Atlas([canvas])
        for image in images:
            for x in range(image.width):
                for y in range(image.height):
                    u, v = atlas.uv(image, (x / (image.width - 1), y / (image.height - 1)))
                    p = int(u * atlas.image.width), int(v * atlas.image.height)
                    self.assertEqual(atlas.image.getpixel(p), image.getpixel((x, y)))

    def test_import(self):
        for name, recipe in ASSETS.items():
            with self.subTest(asset=name):
                asset = convert(assemble(recipe))
                self.assertEqual(asset.manifest(), (MODELS / name / "manifest.lua").read_text())
                self.assertEqual(asset.approximated, 0)
                self.assertEqual(bool(asset.colliders), name.removeprefix(PREFIX) not in ACCESSORIES)
                self.assertEqual(asset.textures, 1)
                self.assertEqual([level["batches"] for level in asset.levels], [1, 1, 1])
                near, medium, far = (level["triangles"] for level in asset.levels)
                self.assertTrue(8000 >= near > medium > far > 0)
                self.assertAlmostEqual(asset.bounds["y"] - asset.bounds["h"] / 2, 0, delta=.005)

    def test_models(self):
        self.assertEqual({p.name for p in MODELS.glob(PREFIX + "*")}, set(ASSETS))
        for name in ASSETS:
            with self.subTest(asset=name):
                source = Source((MODELS / name / "model.glb").read_bytes())
                meshes = source.doc["meshes"]
                self.assertEqual([mesh["name"] for mesh in meshes], ["LOD0", "LOD1", "LOD2"])
                image, = source.doc["images"]
                with Image.open(BytesIO(source.view(image["bufferView"]))) as png:
                    self.assertEqual((png.format, png.mode), ("PNG", "RGB"))
                    self.assertLessEqual(max(png.size), 2048)
                    png.verify()
                for mesh in meshes:
                    primitive, = mesh["primitives"]
                    self.check_surface(source, primitive)

    def check_surface(self, source, part):
        attrs = part["attributes"]
        material = source.element("materials", part["material"])
        self.assertIn("baseColorTexture", material["pbrMetallicRoughness"])
        points, indices = surface(source, part)
        uv = np.array(source.read(attrs["TEXCOORD_0"], "TEXCOORD_0"))
        self.assertEqual(len(uv), len(points))
        self.assertTrue(np.all((uv > 0) & (uv < 1)))
        normals = np.array(source.read(attrs["NORMAL"], "NORMAL"))
        faces = np.array(indices).reshape(-1, 3)
        a, b, c = np.array(points)[faces.T]
        cross = np.cross(b - a, c - a)
        self.assertTrue(np.all(np.linalg.norm(cross, axis=1) > 1e-10), "Degenerate face")
        self.assertTrue(np.all((cross * normals[faces].sum(axis=1)).sum(axis=1) > 0), "Reversed face")


if __name__ == "__main__":
    unittest.main()
