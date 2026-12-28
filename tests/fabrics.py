"""Verify the shipped masks, the per-tile mip boundaries and the layout consumed by GLSL."""

import re
import sys
import unittest
from hashlib import sha256
from pathlib import Path

from PIL import Image, ImageChops, ImageStat

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts/characters/fabrics"))

from build import MOTIFS, OUTPUT, TILES, atlas
from swatches import samples


class Fabrics(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with Image.open(OUTPUT) as image:
            cls.texture = image.copy()
        source = (ROOT / "shaders/fabrics.glsl").read_text()
        table = source.split("fabricTiles[132]", 1)[1].split(";", 1)[0]
        cls.slots = [tuple(map(float, row.split(","))) for row in re.findall(r"vec4\(([^)]*)\)", table)]
        size = re.search(r"fabricSize = vec2\(([^)]*)\)", source)
        cls.size = tuple(map(float, size[1].split(",")))

    def test_opaque_atlas(self):
        self.assertEqual(self.texture.mode, "RGB")
        self.assertEqual(self.texture.size, (2048, 4096))
        self.assertEqual(self.texture.size, self.size)
        self.assertIsNone(ImageChops.difference(self.texture, atlas()).getbbox(), "Stale fabric atlas")

    def test_legacy_masks(self):
        """Pin the pixels of the first 64 repeats, four trims and 24 decals, independent of PNG compression."""
        original = self.texture.crop((0, 0, 2048, 2048))
        self.assertEqual(sha256(original.tobytes()).hexdigest(),
                         "9c19710bb181baa092e457b07c5545655cb37430b093aacfaefa2b357f0cd45b")

    def test_layout(self):
        """The final independent mip must sample one texel belonging only to this tile."""
        self.assertEqual(len(TILES), 132)
        self.assertEqual(len(self.slots), 132)
        decals = [(i%8*256+128, i//8*256+1408, 256) for i in range(32)]
        used = Image.new("L", self.texture.size)
        for (draw, x, y, side), slot in zip(TILES + MOTIFS, self.slots + decals, strict=True):
            with self.subTest(tile=draw.__name__):
                self.assertEqual((x, y, side), slot[:3])
                self.assertIn(side, (128, 256, 512))
                left, top = x-side//2, y-side//2
                self.assertEqual((left % side, top % side), (0, 0))
                self.assertGreaterEqual(min(left, top), 0)
                self.assertLessEqual(left+side, self.texture.width)
                self.assertLessEqual(top+side, self.texture.height)
                box = (left, top, left+side, top+side)
                self.assertIsNone(used.crop(box).getbbox(), "Overlapping tiles")
                used.paste(255, box)

    def test_wrap(self):
        """Both one-eighth borders, including their corners, must repeat at each divisible mip size."""
        for draw, x, y, side in TILES + MOTIFS:
            tile = self.texture.crop((x-side//2, y-side//2, x+side//2, y+side//2))
            while side >= 8:
                for axis in (tile, tile.transpose(Image.Transpose.TRANSPOSE)):
                    a = axis.crop((0, 0, side//4, side))
                    b = axis.crop((3*side//4, 0, side, side))
                    self.assertIsNone(ImageChops.difference(a, b).getbbox(), draw.__name__)
                side //= 2
                tile = tile.reduce(2)

    def test_previews(self):
        with Image.open(OUTPUT.with_name("swatches.png")) as preview:
            self.assertEqual(preview.mode, "RGBA")
            self.assertEqual(preview.size, (2048, 4096))
            expected = samples(self.texture, TILES, MOTIFS)
            self.assertEqual(preview.tobytes(), expected.tobytes())

    def test_legacy_previews(self):
        """Check all 246 original swatches in their new locations, in the old sheet's order."""
        digest = sha256()
        with Image.open(OUTPUT.with_name("swatches.png")) as preview:
            for start, count in ((0, 64), (128, 64), (256, 64), (384, 6), (398, 24), (430, 24)):
                for slot in range(start, start+count):
                    x, y = slot%16*128, slot//16*128
                    digest.update(preview.crop((x, y, x+128, y+128)).tobytes())
        self.assertEqual(digest.hexdigest(), "bf7dddfdef602b74932e2a0c55c7af08873132279c950b40a08ec4a28dfc3abb")

    def test_motifs(self):
        self.assertEqual(len(MOTIFS), 32)
        unique = set()
        for draw, x, y, side in MOTIFS:
            sample = self.texture.crop((x-96, y-96, x+96, y+96))
            unique.add(sample.tobytes())
            l, t, r, b = sample.getbbox()
            self.assertGreaterEqual(min(l, t, 192-r, 192-b), 3, draw.__name__)
            self.assertGreater(min(r-l, b-t), 96, draw.__name__)
            self.assertGreater(min(ImageStat.Stat(sample).stddev), 10, draw.__name__)
        self.assertEqual(len(unique), len(MOTIFS))

    def test_print_contrast(self):
        """At five millimetres per pixel every patterned cloth still needs a visible ink."""
        unique = set()
        for i, (x, y, side, repeats) in enumerate(self.slots[1:128], 2):
            half = 3*side/8
            pixels = round(200/repeats)
            sample = self.texture.crop((x-half, y-half, x+half, y+half))
            small = sample.resize((pixels, pixels), Image.Resampling.BOX)
            self.assertGreater(max(ImageStat.Stat(small).stddev[:2]), 10, f"Print {i}")
            unique.add(sample.resize((32, 32), Image.Resampling.BOX).tobytes())
        self.assertEqual(len(unique), 127)


if __name__ == "__main__":
    unittest.main()
