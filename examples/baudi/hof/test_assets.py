"""Verify the deployed yard, including visible text on both sides of each billboard."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ASSETS, ROOT, assemble
from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert

MODELS = ROOT / "assets/objects"
PAVEMENT = {"parkplatz", "lieferweg", "gartenboden"}
DECOR = {"gartenschild", "obstschild", "erdschild", "giesskanne", "blumenampel",
         "sonnenhut", "margeriten", "lavendel", "petunien"}


class Courtyard(unittest.TestCase):
    def test_build(self):
        self.assertEqual({p.name for p in MODELS.glob("baudi_hof_*")}, set(ASSETS))
        for name, recipe in ASSETS.items():
            with self.subTest(asset=name):
                result = convert(assemble(recipe))
                self.assertEqual(result.manifest(), (MODELS / name / "manifest.lua").read_text())
                self.assertEqual(result.approximated, 0)
                self.assertEqual(bool(result.colliders), recipe.__name__ not in PAVEMENT | DECOR)
                near, mid, far = [level["triangles"] for level in result.levels]
                self.assertTrue(4000 >= near > mid > far > 0)
                self.assertTrue(all(1 <= level["batches"] <= 3 for level in result.levels))
                if recipe.__name__ not in PAVEMENT | DECOR:
                    self.assertAlmostEqual(result.bounds["y"] - result.bounds["h"]/2, 0, delta=.002)

    def test_meshes(self):
        for name in ASSETS:
            with self.subTest(asset=name):
                model = Source((MODELS / name / "model.glb").read_bytes())
                self.assertEqual([m["name"] for m in model.doc["meshes"]], ["LOD0", "LOD1", "LOD2"])
                for image in model.doc["images"]:
                    with Image.open(BytesIO(model.view(image["bufferView"]))) as png:
                        self.assertEqual((png.format, png.mode), ("PNG", "RGB"))
                        self.assertLessEqual(max(png.size), 2048)
                        png.verify()
                for mesh in model.doc["meshes"]:
                    for part in mesh["primitives"]:
                        self.check_surface(model, part)

    def check_surface(self, model, part):
        material = model.element("materials", part["material"])
        self.assertIn("baseColorTexture", material["pbrMetallicRoughness"])
        vertices, indices = surface(model, part)
        attrs = part["attributes"]
        uv = np.array(model.read(attrs["TEXCOORD_0"], "TEXCOORD_0"))
        self.assertEqual(len(vertices), len(uv))
        self.assertTrue(np.all((0 <= uv) & (uv <= 1)))
        normals = np.array(model.read(attrs["NORMAL"], "NORMAL"))
        corners = np.array(indices).reshape(-1, 3)
        a, b, c = np.array(vertices)[corners.T]
        areas = np.cross(b-a, c-a)
        self.assertTrue(np.all(np.linalg.norm(areas, axis=1) > 1e-10), "Degenerate face")
        self.assertTrue(np.all((areas * normals[corners].sum(axis=1)).sum(axis=1) > 0), "Reversed face")

    def test_billboard_prints(self):
        for variant in (1, 2):
            model = Source((MODELS / f"baudi_hof_reklame{variant}/model.glb").read_bytes())
            for mesh in model.doc["meshes"]:
                panels, = [p for p in mesh["primitives"] if len(surface(model, p)[1]) == 12]
                attrs = panels["attributes"]
                x, y, z = np.array(surface(model, panels)[0]).T
                u, v = np.array(model.read(attrs["TEXCOORD_0"], "TEXCOORD_0")).T
                nz = np.array(model.read(attrs["NORMAL"], "NORMAL"))[:, 2]
                self.assertEqual(set(nz), {-1, 1})
                self.assertTrue(np.all(nz*z > 0))
                self.assertTrue(np.all(nz*x*(u-.5) > 0), "Mirrored artwork")
                self.assertTrue(np.all((y-y.mean())*(v-.5) < 0), "Upside-down artwork")


if __name__ == "__main__":
    unittest.main()
