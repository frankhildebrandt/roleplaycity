"""Check the shipped flash sheet, its Lua catalogue and each vector recipe offline."""

import sys
import unittest
from pathlib import Path

from PIL import Image, ImageChops, ImageStat

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts/characters/ink"))

import flash
import nocturne
from inkpen import render


class TattooMotifs(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.sheet = Image.open(ROOT / "assets/characters/ink/flash.png")
        cls.addClassCleanup(cls.sheet.close)
        cls.alpha = cls.sheet.getchannel("A")

    def cell(self, number):
        """Read a saved one-based ID independently of the generator's packing loop."""
        row, column = divmod(number-1, 8)
        x, y = 256*column, 256*row
        return self.alpha.crop((x, y, x+256, y+256))

    def test_texture(self):
        self.assertEqual(self.sheet.format, "PNG")
        self.assertEqual(self.sheet.mode, "RGBA")
        self.assertEqual(self.sheet.size, (2048, 1024))
        self.assertEqual(self.sheet.getextrema(), ((255, 255),)*3 + ((0, 255),))

    def test_catalogue(self):
        path = ROOT / "games/linden/tattoos/motifs.lua"
        self.assertEqual(path.read_text(encoding="utf-8"), flash.catalogue())
        names = [name for name, _ in flash.MOTIFS]
        self.assertEqual(len(names), 32)
        self.assertEqual(len(set(names)), 32)
        for name in names:
            self.assertTrue(name.strip() == name and 0 < len(name) <= 18, name)

    def test_coverage(self):
        """Keep ink away from neighbouring cells while preserving fine edge coverage."""
        for number in range(1, 33):
            with self.subTest(motif=number):
                mask = self.cell(number)
                self.assertIsNotNone(mask.getbbox())
                left, top, right, bottom = mask.getbbox()
                self.assertGreaterEqual(min(left, top, 256-right, 256-bottom), 8)
                width, height = right-left, bottom-top
                if number in (8, 15, 24, 31):
                    self.assertGreater(width, 2.75*height)
                else:
                    self.assertGreater(min(width, height), 150)
                hist = mask.histogram()
                self.assertGreater(hist[255], 1000)
                self.assertGreater(sum(hist[1:-1]), 512)
                self.assertGreater(hist[0], 32768)

    def test_thumbnails(self):
        """Catch eroded line work and near-duplicates after downsampling."""
        previews = []
        for number in range(1, 33):
            small = self.cell(number).resize((32, 32), Image.Resampling.BOX)
            self.assertGreater(sum(small.histogram()[96:]), 24, number)
            for other, previous in enumerate(previews, 1):
                diff = ImageChops.difference(previous, small)
                self.assertGreater(ImageStat.Stat(diff).mean[0], 5, (other, number))
            previews.append(small)

    def test_recipes(self):
        """Detect swapped rows, stale artwork and pixel changes without writing files."""
        for number, (name, recipe) in enumerate(flash.MOTIFS, 1):
            with self.subTest(motif=number, name=name):
                delta = ImageChops.difference(self.cell(number), render(recipe))
                self.assertIsNone(delta.getbbox())

    def test_new_flash(self):
        """Keep all 32 layered designs, captions and tint previews in lockstep."""
        directory = ROOT / "assets/characters/ink"
        names = [name for name, _ in nocturne.MOTIFS]
        self.assertEqual(len(names), 32)
        self.assertEqual(len(set(names)), 32)
        catalogue = (ROOT / "games/linden/tattoos/nocturne.lua").read_text(encoding="utf-8")
        self.assertEqual(catalogue.split('"')[1::2], names)
        with Image.open(directory / "nocturne.png") as atlas, Image.open(directory / "swatches.png") as swatches:
            self.assertEqual(atlas.size, (2048, 1024))
            for i, (name, recipe) in enumerate(nocturne.MOTIFS):
                x, y = 256*(i%8), 256*(i//8)
                tile = atlas.crop((x, y, x+256, y+256))
                self.assertIsNotNone(tile.getbbox(), name)
                self.assertTrue(tile.tobytes() == nocturne.render(recipe).tobytes(), name)
            self.assertTrue(swatches.tobytes() == nocturne.swatches(atlas).tobytes())

    def test_rebuild(self):
        """Verify the complete packing path, including the hidden RGB pixels."""
        rebuilt = flash.atlas()
        self.assertEqual(rebuilt.mode, self.sheet.mode)
        self.assertEqual(rebuilt.size, self.sheet.size)
        self.assertTrue(rebuilt.tobytes() == self.sheet.tobytes())


if __name__ == "__main__":
    unittest.main()
