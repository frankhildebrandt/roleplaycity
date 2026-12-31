"""Measure the deployed workbench independently of its Greenware recipe."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ROOT
from objects.glb import Source


class Workbench(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.glb = Source((ROOT / "assets/objects/ganghof_werkbank/model.glb").read_bytes())
        cls.meshes = cls.glb.doc["meshes"]

    def vertices(self, part, key="POSITION"):
        return np.array(self.glb.read(part["attributes"][key], key))

    def image(self, texture):
        ref = self.glb.element("textures", texture["index"])
        image = self.glb.element("images", ref["source"])
        with Image.open(BytesIO(self.glb.view(image["bufferView"]))) as png:
            return np.array(png.convert("RGB"))

    def test_support(self):
        """Check the cap, vice foot, both pipe walls and the two ends of the hammer."""
        for level, mesh in enumerate(self.meshes):
            points = np.vstack([self.vertices(part) for part in mesh["primitives"]])
            x, y, z = points.T
            plate = y[(abs(x) > 1.65) & (abs(z) > .51)]
            self.assertAlmostEqual(plate.max(), .956, places=5)
            areas = {
                "vice": (abs(x+1.05) < .24) & (abs(z-.154) < .24),
                "handle": (x > .66) & (x < 1.08) & (abs(z+.211) < .03),
                "head": (x > 1.10) & (x < 1.19) & (abs(z+.133) < .025),
            }
            for centre, height in ((-.619, .316), (-.274, .474)):
                radius = np.hypot(x-centre, z+.272)
                areas[f"pipe {centre}"] = radius < .145
                rim = radius[np.isclose(y, .956+height) & (radius < .145)]
                if level < 2:
                    self.assertGreaterEqual(rim.min(), .1299)
                    self.assertGreater(np.ptp(rim), .007)
            for name, mask in areas.items():
                with self.subTest(lod=level, part=name):
                    self.assertAlmostEqual(y[mask & (y > .84)].min(), plate.max(), places=5)
            if level < 2:
                stack = y[(abs(z) < .44) & (abs(x-.646) < .77) & (y > .24) & (y < .49)]
                np.testing.assert_allclose(np.unique(stack), .2465+.031*np.arange(7), atol=.00001)

    def test_finishes(self):
        """Sample the mapped fittings and the oak in the deployed near level."""
        self.assertEqual([len(m["primitives"]) for m in self.meshes], [2, 2, 1])
        for part in self.meshes[0]["primitives"]:
            material = self.glb.element("materials", part["material"])
            pbr = material["pbrMetallicRoughness"]
            orm = self.image(pbr["metallicRoughnessTexture"])
            self.assertEqual(pbr["metallicFactor"], 1)
            if "normalTexture" in material:
                normal = self.image(material["normalTexture"])
                self.assertEqual(orm.shape, normal.shape)
                self.assertGreater(np.ptp(normal[:, :, 0]), 0)
                self.assertEqual(orm[:, :, 2].max(), 0)
            else:
                uv = self.vertices(part, "TEXCOORD_0")
                u, v = ((uv % 1)*orm.shape[1::-1]).astype(int).T
                self.assertGreater(np.ptp(orm[v, u, 2]), 180)
                self.assertGreater(np.ptp(orm[v, u, 1]), 90)


if __name__ == "__main__":
    unittest.main()
