"""Exercise the actual GLB pipeline and inspect all installed Baudi building assets offline."""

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


class Building(unittest.TestCase):
    def test_import(self):
        for name, recipe in ASSETS.items():
            with self.subTest(asset=name):
                asset = convert(assemble(recipe))
                self.assertEqual(asset.manifest(), (MODELS / name / "manifest.lua").read_text())
                self.assertEqual(asset.approximated, 0)
                self.assertEqual(len(asset.levels), 3)
                near, medium, far = (level["triangles"] for level in asset.levels)
                self.assertTrue(8000 >= near > medium > far > 0)
                self.assertLessEqual(max(lod["batches"] for lod in asset.levels), 5)
                for box in asset.colliders:
                    self.assertGreater(min(box[k] for k in ("w", "d", "h")), 0)
                    self.assertEqual(box["yaw"], 0)

    def test_meshes(self):
        for name in ASSETS:
            with self.subTest(asset=name):
                glb = Source((MODELS / name / "model.glb").read_bytes())
                meshes = glb.doc["meshes"]
                self.assertEqual([m["name"] for m in meshes], ["LOD0", "LOD1", "LOD2"])
                for image in glb.doc["images"]:
                    self.assertNotIn("uri", image)
                    with Image.open(BytesIO(glb.view(image["bufferView"]))) as png:
                        self.assertEqual(png.format, "PNG")
                        self.assertEqual(png.mode, "RGB")
                        png.verify()
                for mesh in meshes:
                    for part in mesh["primitives"]:
                        self.check_surface(glb, part)

    def check_surface(self, glb, part):
        attributes = part["attributes"]
        material = glb.element("materials", part["material"])
        self.assertIn("baseColorTexture", material["pbrMetallicRoughness"])
        points, indices = surface(glb, part)
        self.assertEqual(len(points), len(glb.read(attributes["TEXCOORD_0"], "TEXCOORD_0")))
        normals = np.array(glb.read(attributes["NORMAL"], "NORMAL"))
        faces = np.array(indices).reshape(-1, 3)
        a, b, c = np.array(points)[faces.T]
        cross = np.cross(b-a, c-a)
        self.assertTrue(np.all(np.linalg.norm(cross, axis=1) > 1e-10), "Degenerate face")
        self.assertTrue(np.all((cross * normals[faces].sum(axis=1)).sum(axis=1) > 0), "Reversed face")

    def test_thresholds(self):
        shell = convert(assemble(ASSETS["baudi_haus_halle"]))
        bounds = shell.bounds
        self.assertLessEqual(bounds["z"] + bounds["d"]/2, 2)
        leaf = convert(assemble(ASSETS["baudi_haus_schiebetuer"]))
        self.assertEqual(len(leaf.colliders), 1)
        self.assertAlmostEqual(leaf.colliders[0]["w"], 1.4, places=5)
        self.assertLessEqual(leaf.bounds["d"], .24)
        self.assertLessEqual(.014 + leaf.bounds["h"], 2.45)


if __name__ == "__main__":
    unittest.main()
