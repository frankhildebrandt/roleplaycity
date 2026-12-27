"""Exercise the real importer and the deployed GLBs. No window or server needed."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ASSETS, ROOT
from export import assemble
from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert

MODELS = ROOT / "assets/objects"
SOLIDS = {
    "halle", "anbau", "schiebetuer", "stele", "kuebel", "kuestenwagen", "fahrzeugpodest",
    "felgendisplay", "lackwand", "sessel", "beratungstisch", "verkaufstheke",
}


class Package(unittest.TestCase):
    def test_import(self):
        for name, recipe in ASSETS.items():
            with self.subTest(asset=name):
                asset = convert(assemble(recipe))
                self.assertEqual(asset.manifest(), (MODELS / name / "manifest.lua").read_text())
                self.assertEqual(asset.approximated, 0)
                self.assertEqual(bool(asset.colliders), recipe.__name__ in SOLIDS)
                near, medium, far = [level["triangles"] for level in asset.levels]
                self.assertTrue(8000 >= near > medium > far > 0)
                self.assertTrue(all(level["batches"] <= 4 for level in asset.levels))
                if recipe.__name__ not in ("halle", "anbau", "pflaster"):
                    self.assertAlmostEqual(asset.bounds["y"] - asset.bounds["h"]/2, 0, delta=.01)

    def test_models(self):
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
                        self.check_surface(source, part)

    def check_surface(self, source, part):
        attrs = part["attributes"]
        material = source.element("materials", part["material"])
        self.assertIn("baseColorTexture", material["pbrMetallicRoughness"])
        points, indices = surface(source, part)
        self.assertEqual(len(points), len(source.read(attrs["TEXCOORD_0"], "TEXCOORD_0")))
        normals = np.array(source.read(attrs["NORMAL"], "NORMAL"))
        faces = np.array(indices).reshape(-1, 3)
        a, b, c = np.array(points)[faces.T]
        cross = np.cross(b-a, c-a)
        self.assertTrue(np.all(np.linalg.norm(cross, axis=1) > 1e-10), "Degenerate face")
        self.assertTrue(np.all((cross * normals[faces].sum(axis=1)).sum(axis=1) > 0), "Reversed face")


if __name__ == "__main__":
    unittest.main()
