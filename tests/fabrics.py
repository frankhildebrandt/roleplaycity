"""Verify the shipped masks, the per-tile mip boundaries and the layout consumed by GLSL."""

import re
import sys
import unittest
from pathlib import Path

from PIL import Image, ImageChops, ImageStat

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts/characters/fabrics"))

from build import OUTPUT, TILES, atlas


class Fabrics(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with Image.open(OUTPUT) as image:
            cls.texture = image.copy()
        source = (ROOT / "shaders/fabrics.glsl").read_text()
        table = source.split("fabricTiles[20]", 1)[1].split(";", 1)[0]
        cls.slots = [tuple(map(float, row.split(","))) for row in re.findall(r"vec4\(([^)]*)\)", table)]

    def test_opaque_atlas(self):
        self.assertEqual(self.texture.mode, "RGB")
        self.assertEqual(self.texture.size, (1024, 1024))
        self.assertIsNone(ImageChops.difference(self.texture, atlas()).getbbox(), "Stale fabric atlas")

    def test_layout(self):
        """The final independent mip must sample one texel belonging only to this tile."""
        self.assertEqual(len(TILES), 20)
        self.assertEqual(len(self.slots), 20)
        used = Image.new("L", self.texture.size)
        for (draw, x, y, side), slot in zip(TILES, self.slots):
            with self.subTest(tile=draw.__name__):
                self.assertEqual((x, y, side), slot[:3])
                self.assertIn(side, (128, 256, 512))
                left, top = x-side//2, y-side//2
                self.assertEqual((left % side, top % side), (0, 0))
                self.assertTrue(min(left, top) >= 0 and max(left, top)+side <= 1024)
                box = (left, top, left+side, top+side)
                self.assertIsNone(used.crop(box).getbbox(), "Overlapping tiles")
                used.paste(255, box)

    def test_wrap(self):
        """Both one-eighth borders, including their corners, must repeat the active area."""
        for draw, x, y, side in TILES:
            tile = self.texture.crop((x-side//2, y-side//2, x+side//2, y+side//2))
            for axis in (tile, tile.transpose(Image.Transpose.TRANSPOSE)):
                a = axis.crop((0, 0, side//4, side))
                b = axis.crop((3*side//4, 0, side, side))
                self.assertIsNone(ImageChops.difference(a, b).getbbox(), draw.__name__)

    def test_print_contrast(self):
        """At five millimetres per pixel every patterned cloth still needs a visible ink."""
        for i, (x, y, side, repeats) in enumerate(self.slots[1:16], 2):
            half = 3*side/8
            pixels = round(200/repeats)
            sample = self.texture.crop((x-half, y-half, x+half, y+half))
            small = sample.resize((pixels, pixels), Image.Resampling.BOX)
            self.assertGreater(max(ImageStat.Stat(small).stddev[:2]), 10, f"Print {i}")


if __name__ == "__main__":
    unittest.main()
