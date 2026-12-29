"""Check the Schichtwechsel catalogue against the shipped sheets and the four earlier collections."""

import sys
import unittest
from pathlib import Path

from PIL import Image, ImageChops, ImageOps, ImageStat

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tattoo_atelier import ASSETS, ROOT, SKINS, cell, contrast, silhouette

import flash
import nocturne
from abgrund import build as abgrund
from atelier import build as atelier
from schicht import build

ORDER = (
    ("Werft & Werk", "Last_am_Haken Kaischlepper Trockendock Netzhering Zündfunke Eiserner_Mohn Öldurst Lichtbogen"),
    ("Flickwerk", "Laut Saitenriss Knopfkopp Heftstich Tassensprung Dosenknick Zweitschlüssel Restwärme"),
    ("Kiezgeschäfte", "Molenmöwe Hoflicht Kioskkröte Betondistel Aufs_Gramm Zweitnummer Scheinblüte Schmuggelpost"),
    ("Nachtloge", "Letzte_Runde Pulsprobe Tanzklinge Neonreiher Goldzahn Logenplatz Siegelring Kaiserpfau"),
)


class TattooSchicht(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.art = Image.open(ASSETS / "schicht.png")
        cls.addClassCleanup(cls.art.close)
        cls.preview = Image.open(ASSETS / "schicht-swatches.png")
        cls.addClassCleanup(cls.preview.close)

    def test_catalogue(self):
        """Keep the saved ID order independent of the drawing modules."""
        lua = (ROOT / "games/linden/tattoos/schicht.lua").read_text(encoding="utf-8")
        self.assertEqual(lua, build.catalogue())
        self.assertEqual(build.FIRST, 265)
        self.assertEqual(len(build.GROUPS), len(ORDER))
        names = {name for book in (flash, nocturne, atelier, abgrund) for name, *_ in book.MOTIFS}
        for (page, group), (title, order) in zip(build.GROUPS, ORDER):
            self.assertEqual(page, title)
            self.assertEqual([name for name, _, _ in group], [s.replace("_", " ") for s in order.split()])
            for name, mm, _ in group:
                self.assertNotIn(name, names)
                names.add(name)
                self.assertIs(type(mm), int, name)
                self.assertTrue(12 <= mm <= 1000, name)
        self.assertEqual(len(names), 296)

    def test_shapes(self):
        """Compare alpha masks without colour or size, including horizontally mirrored copies."""
        masks = []
        for book, count in (("flash", 32), ("nocturne", 32), ("atelier", 100), ("abgrund", 100)):
            with Image.open(ASSETS / (book + ".png")) as old:
                masks.extend(silhouette(cell(old, i)) for i in range(count))
        monochrome = 0
        for i in range(32):
            tile = cell(self.art, i)
            r, g, b, alpha = tile.split()
            monochrome += r.tobytes() == g.tobytes() == b.tobytes()
            hist = alpha.histogram()
            self.assertGreater(hist[255], 6000, i+265)
            self.assertGreater(sum(hist[1:-1]), 600, i+265)
            small = alpha.resize((32, 32), Image.Resampling.BOX)
            self.assertGreater(sum(small.histogram()[96:]), 120, i+265)
            mask = silhouette(tile)
            for view in (mask, ImageOps.mirror(mask)):
                for previous, other in enumerate(masks, 1):
                    delta = ImageChops.difference(view, other)
                    self.assertGreater(ImageStat.Stat(delta).mean[0], 10, (previous, i+265))
            masks.append(mask)
        self.assertEqual(monochrome, 11)

    def test_colours(self):
        """Check the compact rows against Nocturne's independent tint and placement code."""
        reference = nocturne.swatches(self.art)
        for i in range(320):
            dye, index = divmod(i, 32)
            x = (index%8 + (8 if dye >= 8 else 0))*96
            y = (index//8 + dye%8*4)*96
            tile = cell(self.preview, i, 96)
            self.assertTrue(tile.tobytes() == reference.crop((x, y, x+96, y+96)).tobytes(), (index+265, dye+1))
            for skin in SKINS:
                delta = contrast(tile, skin)
                self.assertGreater(sum(delta[8:]), 32, (index+265, dye+1, hex(skin)))
                if dye >= 8:
                    self.assertGreater(sum(delta[16:]), 100, (index+265, dye+1, hex(skin)))

    def test_rebuild(self):
        for sheet, size in ((self.art, (2048, 1024)), (self.preview, (3072, 960))):
            self.assertEqual((sheet.format, sheet.mode, sheet.size), ("PNG", "RGBA", size))
        self.assertTrue(self.art.tobytes() == build.atlas().tobytes())
        self.assertTrue(self.preview.tobytes() == build.swatches(self.art).tobytes())


if __name__ == "__main__":
    unittest.main()
