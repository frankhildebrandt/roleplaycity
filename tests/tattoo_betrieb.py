"""Check the packed Fundstücke cells against the older sheets and the studio's pigment order."""

import unittest

from PIL import Image, ImageChops, ImageOps, ImageStat

from tattoo_atelier import ASSETS, ROOT, SKINS, cell, contrast, silhouette

import flash
import nocturne
from abgrund import build as abgrund
from atelier import build as atelier
from betrieb import build
from schicht import build as schicht

ORDER = (
    ("Wattfein", ["Klammerherz", "Wolkeneisen", "Trommelsee", "Sockenkomet"]),
    ("Glutmöwe", ["Glutrad", "Ofenwache", "Letztes Stück", "Schotenglück"]),
    ("Zweitfaden", ["Bandschnitt", "Stopfglück", "Tanzkarte", "Fingerhutstrauß"]),
)


class TattooBetrieb(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.art = Image.open(ASSETS / "betrieb.png")
        cls.addClassCleanup(cls.art.close)
        cls.preview = Image.open(ASSETS / "betrieb-swatches.png")
        cls.addClassCleanup(cls.preview.close)

    def test_catalogue(self):
        """Keep the saved ID order and printed names independent of the drawing modules."""
        lua = (ROOT / "games/linden/tattoos/betrieb.lua").read_text(encoding="utf-8")
        self.assertEqual(lua, build.catalogue())
        self.assertEqual(build.FIRST, 297)
        self.assertEqual(len(build.GROUPS), len(ORDER))
        names = {name for book in (flash, nocturne, atelier, abgrund, schicht) for name, *_ in book.MOTIFS}
        for (page, group), (title, order) in zip(build.GROUPS, ORDER):
            self.assertEqual(page, title)
            self.assertEqual([name for name, _, _ in group], order)
            for name, mm, _ in group:
                self.assertNotIn(name, names)
                names.add(name)
                self.assertIs(type(mm), int, name)
                self.assertTrue(12 <= mm <= 1000, name)
        self.assertEqual(len(names), 308)

    def test_rebuild_and_padding(self):
        """Verify the exact shipped pixels, including unused cells in both final rows."""
        for sheet, size, rows, columns, count in ((self.art, 256, 2, 8, 12), (self.preview, 96, 4, 32, 120)):
            self.assertEqual((sheet.format, sheet.mode), ("PNG", "RGBA"))
            self.assertEqual(sheet.size, (columns*size, rows*size))
            for i in range(count, rows*columns):
                self.assertFalse(any(cell(sheet, i, size).tobytes()), i)
        self.assertTrue(self.art.tobytes() == build.atlas().tobytes())
        self.assertTrue(self.preview.tobytes() == atelier.swatches(self.art, 12).tobytes())

    def test_silhouettes(self):
        """Ignore colour and scale when checking for repeats, including mirrored copies."""
        masks = []
        for book, count in (("flash", 32), ("nocturne", 32), ("atelier", 100), ("abgrund", 100), ("schicht", 32)):
            with Image.open(ASSETS / (book + ".png")) as old:
                masks.extend(silhouette(cell(old, i)) for i in range(count))
        for i in range(12):
            tile = cell(self.art, i)
            left, top, right, bottom = tile.getbbox()
            self.assertGreaterEqual(min(left, top, 256-right, 256-bottom), 8)
            alpha = tile.getchannel("A")
            self.assertGreater(alpha.histogram()[255], 6000, i+297)
            small = alpha.resize((32, 32), Image.Resampling.BOX)
            self.assertGreater(sum(small.histogram()[96:]), 120, i+297)
            mask = silhouette(tile)
            for view in (mask, ImageOps.mirror(mask)):
                for previous, other in enumerate(masks, 1):
                    delta = ImageChops.difference(view, other)
                    self.assertGreater(ImageStat.Stat(delta).mean[0], 10, (previous, i+297))
            masks.append(mask)

    def test_pigments(self):
        """Check all four preview rows against Nocturne and all six skin samples."""
        reference = nocturne.swatches(self.art.crop((0, 0, 2048, 1024)))
        for i in range(120):
            dye, index = divmod(i, 12)
            x = (index%8 + (8 if dye >= 8 else 0))*96
            y = (index//8 + dye%8*4)*96
            tile = cell(self.preview, i, 96)
            self.assertTrue(tile.tobytes() == reference.crop((x, y, x+96, y+96)).tobytes(), (index+297, dye+1))
            for skin in SKINS:
                delta = contrast(tile, skin)
                self.assertGreater(sum(delta[8:]), 32, (index+297, dye+1, hex(skin)))
                if dye >= 8:
                    self.assertGreater(sum(delta[16:]), 100, (index+297, dye+1, hex(skin)))


if __name__ == "__main__":
    unittest.main()
