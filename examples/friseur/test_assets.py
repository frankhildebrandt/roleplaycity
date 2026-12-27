"""Verify the shipped GLB files and the salon recipes without a GPU, network or game."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ASSETS, ROOT, assemble
from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert

MODELS = ROOT / "assets/objects"
SOLIDS = {
    "haus", "stuhl", "waschplatz", "empfang", "wartebank", "couchtisch",
    "schiebetuer", "konsole", "regal", "rollwagen",
}


class SalonAssets(unittest.TestCase):
    def test_import(self):
        for name, recipe in ASSETS.items():
            with self.subTest(asset=name):
                asset = convert(assemble(recipe))
                self.assertEqual(asset.manifest(), (MODELS / name / "manifest.lua").read_text())
                self.assertEqual(asset.approximated, 0)
                self.assertEqual(bool(asset.colliders), recipe.__name__ in SOLIDS)
                self.assertAlmostEqual(asset.bounds["y"] - asset.bounds["h"]/2, 0, delta=.01)
                high, medium, low = [level["triangles"] for level in asset.levels]
                self.assertTrue(8000 >= high > medium > low > 0)
                self.assertTrue(all(level["batches"] <= 4 for level in asset.levels))

    def test_files(self):
        self.assertEqual(set(ASSETS), {folder.name for folder in MODELS.glob("friseur_*")})
        for name in ASSETS:
            with self.subTest(asset=name):
                source = Source((MODELS / name / "model.glb").read_bytes())
                meshes = source.doc["meshes"]
                self.assertEqual([mesh["name"] for mesh in meshes], ["LOD0", "LOD1", "LOD2"])
                for image in source.doc["images"]:
                    self.assertNotIn("uri", image)
                    with Image.open(BytesIO(source.view(image["bufferView"]))) as png:
                        self.assertEqual(png.format, "PNG")
                        png.verify()
                for mesh in meshes:
                    for part in mesh["primitives"]:
                        self.check_triangles(source, part)

    def test_entrance_pockets(self):
        """Check both moving panels and handles against the visible pier skins at all distances."""
        source = Source((MODELS / "friseur_haus" / "model.glb").read_bytes())
        panels = (-2.418, .026, -.576), (2.418, 2.646, -.424)
        handles = (-1.348, .855, -.669), (1.348, 1.421, -.331)
        for mesh in source.doc["meshes"]:
            for part in mesh["primitives"]:
                points, indices = surface(source, part)
                faces = np.array(points)[np.array(indices).reshape(-1, 3)]
                for low, high in (panels, handles):
                    overlap = (faces.max(axis=1) > low) & (faces.min(axis=1) < high)
                    self.assertFalse(np.any(np.all(overlap, axis=1)), mesh["name"])

    def check_triangles(self, source, part):
        """Detect collapsed and inverted faces, including custom sections of the basin."""
        material = source.element("materials", part["material"])
        self.assertIn("baseColorTexture", material["pbrMetallicRoughness"])
        points, indices = surface(source, part)
        attrs = part["attributes"]
        self.assertEqual(len(points), len(source.read(attrs["TEXCOORD_0"], "TEXCOORD_0")))
        normals = np.array(source.read(attrs["NORMAL"], "NORMAL"))
        faces = np.array(indices).reshape(-1, 3)
        a, b, c = np.array(points)[faces.T]
        cross = np.cross(b-a, c-a)
        self.assertTrue(np.all(np.linalg.norm(cross, axis=1) > 1e-10), "Degenerate face")
        self.assertTrue(np.all((cross * normals[faces].sum(axis=1)).sum(axis=1) > 0), "Reversed face")


if __name__ == "__main__":
    unittest.main()
