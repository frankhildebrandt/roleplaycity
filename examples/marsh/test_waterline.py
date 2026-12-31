"""Check the real tide marks on both gate and quay, including the piles and bevels."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ROOT
from objects.geometry import surface
from objects.glb import Source


class Waterline(unittest.TestCase):
    def test_submerged_faces(self):
        for name, finishes in (("sieltor", 1), ("kaimauer", 2)):
            model = Source((ROOT / "assets/objects" / f"marsch_{name}" / "model.glb").read_bytes())
            for mesh in model.doc["meshes"]:
                with self.subTest(asset=name, lod=mesh["name"]):
                    parts = mesh["primitives"]
                    self.assertLessEqual(len(parts), 4)
                    self.assertEqual(sum(self.crossings(model, p) for p in parts), finishes)

    def crossings(self, model, part):
        """Intersect each straddling edge with the sea and check the actual painted texels."""
        vertices, indices = surface(model, part)
        height = np.array(vertices)[:, 1]+1.55
        faces = np.array(indices).reshape(-1, 3)
        a, b = faces.ravel(), np.roll(faces, -1, axis=1).ravel()
        crossing = (height[a] > 0) & (height[b] < 0)
        if not crossing.any():
            return 0
        a, b = a[crossing], b[crossing]
        v = np.array(model.read(part["attributes"]["TEXCOORD_0"], "TEXCOORD_0"))[:, 1]
        fraction = height[a]/(height[a]-height[b])
        np.testing.assert_allclose(v[a]+fraction*(v[b]-v[a]), .5, rtol=0, atol=1e-6)
        self.assertTrue(np.all(v[a] < v[b]))
        material = model.element("materials", part["material"])
        colour = material["pbrMetallicRoughness"]["baseColorTexture"]
        texture = model.element("textures", colour["index"])
        image = model.element("images", texture["source"])
        with Image.open(BytesIO(model.view(image["bufferView"]))) as printwork:
            rows = np.asarray(printwork.convert("RGB")).mean(axis=2)
        middle = len(rows)//2
        self.assertTrue(np.all(rows[middle] < rows[middle-1]))
        return 1


if __name__ == "__main__":
    unittest.main()
