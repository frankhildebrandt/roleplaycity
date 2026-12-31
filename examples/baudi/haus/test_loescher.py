"""Verify the installed extinguisher, including its material maps and original LOD limits."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ASSETS, ROOT, assemble
from loeschlack import BODY, BRASS, DIAL, HOSE
from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert

NAME = "baudi_haus_loescher"
FOLDER = ROOT / "assets/objects" / NAME


def pixels(source, ref):
    """Decode a texture through the same material reference used by the game."""
    texture = source.element("textures", ref["index"])
    data = source.element("images", texture["source"])
    with Image.open(BytesIO(source.view(data["bufferView"]))) as image:
        return np.asarray(image)


class Extinguisher(unittest.TestCase):
    def test_import(self):
        """Only the rear supports extend past the old wall plane."""
        source = assemble(ASSETS[NAME])
        self.assertTrue(source == assemble(ASSETS[NAME]))
        asset = convert(source)
        self.assertTrue(asset.model == (FOLDER / "model.glb").read_bytes())
        self.assertEqual(asset.manifest(), (FOLDER / "manifest.lua").read_text())
        for level, limit in zip(asset.levels, (496, 220, 56), strict=True):
            self.assertEqual(level["batches"], 1)
            self.assertLessEqual(level["triangles"], limit)
        bounds = asset.bounds
        self.assertAlmostEqual(bounds["w"], .407, delta=.001)
        self.assertAlmostEqual(bounds["h"], 1.44, places=5)
        self.assertAlmostEqual(bounds["z"]+bounds["d"]/2, .295, places=5)
        self.assertLess(bounds["z"]-bounds["d"]/2, -.106)

    def test_shell(self):
        """Check the rolled foot and rounded shoulder on the two closer meshes."""
        source = Source((FOLDER / "model.glb").read_bytes())
        for mesh in source.doc["meshes"][:2]:
            part, = mesh["primitives"]
            points, _ = surface(source, part)
            x, y, z = np.asarray(points).T
            for h, front in ((0, .279), (.012, .295), (.443, .291), (.49, .281), (.548, .21)):
                self.assertTrue(np.any(np.isclose(x, 0) & np.isclose(y, h) & np.isclose(z, front)), mesh["name"])

    def test_clearance(self):
        """Fit one box to the vessel and hose, excluding the plaque and recessed supports."""
        asset = convert(assemble(ASSETS[NAME]))
        self.assertEqual(len(asset.colliders), 1)
        box, = asset.colliders
        centre = np.array([box[k] for k in ("x", "y", "z")])
        half = np.array([box[k] for k in ("w", "h", "d")])/2
        self.assertGreaterEqual(centre[2]-half[2], .05)
        source = Source(asset.model)
        part, = source.doc["meshes"][0]["primitives"]
        points = np.asarray(surface(source, part)[0])
        body = points[(points[:, 1] < 1) & (points[:, 2] > 0)]
        np.testing.assert_allclose(centre-half, body.min(axis=0), atol=.001)
        np.testing.assert_allclose(centre+half, body.max(axis=0), atol=.001)

    def test_maps(self):
        """Read the actual imported surface, including enamel, rubber and metal."""
        source = Source((FOLDER / "model.glb").read_bytes())
        material, = source.doc["materials"]
        pbr = material["pbrMetallicRoughness"]
        self.assertIn("metallicRoughnessTexture", pbr)
        self.assertEqual(material["occlusionTexture"]["index"], pbr["metallicRoughnessTexture"]["index"])
        rgb = pixels(source, pbr["baseColorTexture"])
        orm = pixels(source, pbr["metallicRoughnessTexture"])
        normal = pixels(source, material["normalTexture"])
        left, right = BODY.x//2, (BODY.x+BODY.w)//2
        rows = slice(BODY.y//2, (BODY.y+BODY.h)//2)
        for sheet in (rgb, orm, normal):
            self.assertEqual(sheet.shape, (256, 256, 3))
            self.assertGreater(np.ptp(sheet[:, :, 1]), 20)
            np.testing.assert_array_equal(sheet[rows, left-1:left+1], sheet[rows, right-1:right+1])
        self.assertGreater(orm[BRASS.y//2+16, BRASS.x//2+8, 2], 170)
        self.assertGreater(orm[HOSE.y//2+16, HOSE.x//2+8, 1], 140)
        red, green, _ = rgb[DIAL.y//2:(DIAL.y+DIAL.h)//2, DIAL.x//2:(DIAL.x+DIAL.w)//2].T
        self.assertGreater(np.sum((red > 150) & (green < 80)), 100)
        self.assertGreater(np.sum((green > 100) & (red < 80)), 100)


if __name__ == "__main__":
    unittest.main()
