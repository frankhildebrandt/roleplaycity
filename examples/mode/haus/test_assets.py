"""Rebuild the four kits in memory and inspect the deployed models without a client."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ASSETS, ROOT, assemble
from finishes import DESIGNS
from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert

MODELS = ROOT / "assets/objects"
SHELLS = {"mode_haus_" + design.name for design in DESIGNS}


class Shops(unittest.TestCase):
    def test_import(self):
        for name, recipe in ASSETS.items():
            with self.subTest(asset=name):
                asset = convert(assemble(recipe))
                self.assertEqual(asset.manifest(), (MODELS / name / "manifest.lua").read_text())
                self.assertEqual(asset.approximated, 0)
                if name in SHELLS:
                    self.assertGreater(len(asset.colliders), 1)
                else:
                    solid = name == "mode_haus_bank" or name.startswith("mode_haus_tuer_")
                    self.assertEqual(len(asset.colliders), int(solid))
                close, middle, far = [level["triangles"] for level in asset.levels]
                self.assertTrue(8000 >= close > middle > far > 0)
                self.assertTrue(all(level["batches"] <= 4 for level in asset.levels))

    def test_meshes(self):
        for name in ASSETS:
            with self.subTest(asset=name):
                glb = Source((MODELS / name / "model.glb").read_bytes())
                self.assertEqual([mesh["name"] for mesh in glb.doc["meshes"]], ["LOD0", "LOD1", "LOD2"])
                for image in glb.doc["images"]:
                    self.assertNotIn("uri", image)
                    with Image.open(BytesIO(glb.view(image["bufferView"]))) as png:
                        self.assertEqual(png.format, "PNG")
                        png.verify()
                for mesh in glb.doc["meshes"]:
                    for part in mesh["primitives"]:
                        self.check_part(glb, part, name in SHELLS)

    def check_part(self, glb, part, shell):
        points, indices = surface(glb, part)
        attrs = part["attributes"]
        normals = np.array(glb.read(attrs["NORMAL"], "NORMAL"))
        self.assertEqual(len(glb.read(attrs["TEXCOORD_0"], "TEXCOORD_0")), len(points))
        faces = np.array(indices).reshape(-1, 3)
        triangles = np.array(points)[faces]
        a, b, c = triangles.transpose(1, 0, 2)
        cross = np.cross(b - a, c - a)
        self.assertTrue(np.all(np.linalg.norm(cross, axis=1) > 1e-10), "Degenerate face")
        self.assertTrue(np.all((cross * normals[faces].sum(axis=1)).sum(axis=1) > 0), "Reversed face")
        if shell:
            self.check_clearance(triangles)

    def check_clearance(self, triangles):
        """Check visible triangles as well as the colliders tested in Lua, at every LOD."""
        low, high = triangles.min(axis=1), triangles.max(axis=1)

        def clear(name, start, end):
            overlap = (high > np.array(start) + 1e-5) & (low < np.array(end) - 1e-5)
            self.assertFalse(overlap.all(axis=1).any(), name)

        clear("Entrance", (-1.5, 0.026, -0.5), (1.5, 2.826, 0))
        clear("Sales floor and cross aisle", (-9.5, 0.026, -12.5), (9.5, 2.08, -0.5))
        for x in (-5.5, 5.5):
            clear("Display sight line", (x - 1, 0.28, -1.6), (x + 1, 2.2, 0))


if __name__ == "__main__":
    unittest.main()
