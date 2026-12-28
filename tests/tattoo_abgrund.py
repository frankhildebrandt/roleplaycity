"""Check the Abgrund catalogue and all shipped pixels without writing into the project."""

import sys
import unittest
from pathlib import Path

from PIL import Image, ImageChops, ImageOps, ImageStat

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tattoo_atelier import ASSETS, ROOT, SKINS, cell, contrast, silhouette

import flash
import nocturne
from abgrund import build
from atelier import build as atelier

# Keep persisted IDs independent of the order in which the source modules are imported.
ORDER = (
    "Totengräber Schlangenblick Knochenflügel Letzter_Hafen Blutmond "
    "Kernschmelze Das_Orakel Höllenschlund Salzkönig Sturzflug",
    "Tausendfüßler Kathedralsturz Tauchertod Klagegeist Giftbiss "
    "Schienbruch Lavaader Kühlkreislauf Galgenvogel Neonriss",
    "Kettenfluch Sogtribal Doppelgesicht Sturmwache Aasmotte "
    "Rußdrache Fressrausch Tunnelbrand Prankenhieb Kolbenfresser",
    "Platznaht Spitzenkragen Nachtbiss Kettenhunde Herzzerreißer "
    "Kragentribal Halswirbel Lippenring Stachelkragen Brandviertel",
    "Nachtrevue Kammerflimmern Korsett Leichengeier Letztes_Blatt "
    "Offene_Rippen Falsches_Spiel Grätenbogen Dornenglut Pestdoktor",
    "Zirkusfratze Hirschgrab Reißverschluss Schwarze_Witwe Säuregrinsen "
    "Atemnot Trauerengel Hakentribal Ertrunkene Schleichgang",
    "Stinkefinger Zeitverlust Fleischfalle Pechsträhne Schiffbruch "
    "Nadelwerk Glut_im_Blech Seilriss Keiler Mondhäutung",
    "Stacheldraht Rubinlitze Werftkette Brandungstribal Wirbelreif "
    "Nachtbrücke Fangzahnreif Dornenranken Wachaugen Reifenspur",
    "Lagerschaden Splitterblick Schlundblüte Netzriss Kniescheibe "
    "Sauggriff Zahnkranz Wasserspeier Fratzenglut Kristallhöhle",
    "Fick_dich Zorn Scheiß_drauf Kein_Bock Halt_die_Fresse Giftig Beton Schuld Trotz Keine_Reue",
)


class TattooAbgrund(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.art = Image.open(ASSETS / "abgrund.png")
        cls.addClassCleanup(cls.art.close)
        cls.preview = Image.open(ASSETS / "abgrund-swatches.png")
        cls.addClassCleanup(cls.preview.close)

    def test_catalogue(self):
        lua = (ROOT / "games/linden/tattoos/abgrund.lua").read_text(encoding="utf-8")
        self.assertEqual(lua, build.catalogue())
        self.assertEqual(build.FIRST, 165)
        self.assertEqual(len(build.GROUPS), 10)
        self.assertEqual(len({title for title, _ in build.GROUPS}), 10)
        names = {name for name, _ in (*flash.MOTIFS, *nocturne.MOTIFS, *atelier.MOTIFS)}
        for (_, group), order in zip(build.GROUPS, ORDER):
            self.assertEqual(len(group), 10)
            self.assertEqual([name for name, _, _ in group], [s.replace("_", " ") for s in order.split()])
            for name, _, _ in group:
                self.assertTrue(name.strip() == name and 0 < len(name) <= 18, name)
                self.assertNotIn(name, names)
                names.add(name)
        self.assertEqual(len(names), 264)

    def test_presets_and_proportions(self):
        """Measure the ink bounds on the flat sheet before the renderer wraps them."""
        sizes = set()
        for i, (name, mm, _) in enumerate(build.MOTIFS):
            self.assertIs(type(mm), int, name)
            self.assertTrue(0 < mm <= 1000, name)
            sizes.add(mm)
            x, y, right, bottom = cell(self.art, i).getbbox()
            w, h = (right-x)*mm/256, (bottom-y)*mm/256
            if i < 10:
                self.assertTrue(w > 375 and h > 450, name)
            elif i < 20:
                self.assertTrue(h > 730 and h > 2*w, name)
            elif i < 30:
                self.assertTrue(450 < h < 650 and h > 1.8*w, name)
            elif i < 40 or 70 <= i < 80:
                self.assertGreater(w, h, name)
            elif i < 70:
                self.assertGreater(h, w, name)
            elif i < 90:
                self.assertTrue(.8 < w/h < 1.25, name)
        self.assertGreaterEqual(len(sizes), 70)
        self.assertEqual(max(sizes), 1000)
        self.assertLess(min(sizes), 100)

    def test_layout_and_padding(self):
        for sheet, size, grid, count in ((self.art, 256, (8, 13), 100), (self.preview, 96, (32, 32), 1000)):
            self.assertEqual((sheet.format, sheet.mode), ("PNG", "RGBA"))
            self.assertEqual(sheet.size, (grid[0]*size, grid[1]*size))
            for i in range(count, grid[0]*grid[1]):
                self.assertFalse(any(cell(sheet, i, size).tobytes()), i)

    def test_ink_and_clearance(self):
        monochrome = 0
        for i in range(100):
            with self.subTest(motif=i+165):
                r, g, b, mask = cell(self.art, i).split()
                monochrome += r.tobytes() == g.tobytes() == b.tobytes()
                x, y, right, bottom = mask.getbbox()
                self.assertGreaterEqual(min(x, y, 256-right, 256-bottom), 8)
                hist = mask.histogram()
                self.assertGreater(hist[255], 6000)
                self.assertGreater(sum(hist[1:-1]), 600)
                small = mask.resize((32, 32), Image.Resampling.BOX)
                self.assertGreater(sum(small.histogram()[96:]), 120)
        self.assertTrue(35 <= monochrome <= 65, monochrome)

    def test_unique_silhouettes(self):
        """Ignore colour and scale. Also reject flipped copies, even from the first three sets."""
        masks = []
        for filename, count in (("flash.png", 32), ("nocturne.png", 32), ("atelier.png", 100)):
            with Image.open(ASSETS / filename) as old:
                masks.extend(silhouette(cell(old, i)) for i in range(count))
        for i in range(100):
            mask = silhouette(cell(self.art, i))
            for view in (mask, ImageOps.mirror(mask)):
                for previous, other in enumerate(masks, 1):
                    delta = ImageChops.difference(view, other)
                    self.assertGreater(ImageStat.Stat(delta).mean[0], 10, (previous, i+165))
            masks.append(mask)

    def test_endless_bands(self):
        """Check each joint, its six filtering neighbours and every shorter internal repeat."""
        for number, period in enumerate((56, 112, 112, 112, 56, 224, 112, 112, 112, 32), 235):
            tile = cell(self.art, number-165)
            with self.subTest(motif=number):
                self.assertGreaterEqual(sum(tile.getpixel((16, y))[3] >= 128 for y in range(256)), 8)
                self.assertEqual(tile.crop((16, 0, 17, 256)).tobytes(), tile.crop((239, 0, 240, 256)).tobytes())
                self.assertEqual(tile.crop((10, 0, 22, 256)).tobytes(), tile.crop((234, 0, 246, 256)).tobytes())
                base = tile.crop((16, 0, 16+period, 256)).tobytes()
                for x in range(16+period, 240, period):
                    self.assertTrue(tile.crop((x, 0, x+period, 256)).tobytes() == base, x)

    def test_pigments(self):
        """Use Nocturne as an independent reference, including its reserved rows for dyes 9 and 10."""
        for start in range(0, 100, 32):
            top = start//8*256
            reference = nocturne.swatches(self.art.crop((0, top, 2048, top+1024)))
            for i in range(min(32, 100-start)):
                for dye in range(1, 11):
                    x = (i%8 + (8 if dye >= 9 else 0))*96
                    y = (i//8 + (dye-1)%8*4)*96
                    expected = reference.crop((x, y, x+96, y+96))
                    actual = cell(self.preview, (dye-1)*100+start+i, 96)
                    self.assertTrue(expected.tobytes() == actual.tobytes(), (165+start+i, dye))
                    x, y, right, bottom = actual.getbbox()
                    self.assertGreaterEqual(min(x, y, 96-right, 96-bottom), 1, (165+start+i, dye))

    def test_skin_contrast(self):
        for i in range(1000):
            dye, index = divmod(i, 100)
            tile = cell(self.preview, i, 96)
            for skin in SKINS:
                delta = contrast(tile, skin)
                self.assertGreater(sum(delta[8:]), 32, (index+165, dye+1, hex(skin)))
                if dye+1 in (9, 10):
                    self.assertGreater(sum(delta[16:]), 100, (index+165, dye+1, hex(skin)))

    def test_rebuild(self):
        for i, (name, _, paint) in enumerate(build.MOTIFS):
            self.assertTrue(cell(self.art, i).tobytes() == nocturne.render(paint).tobytes(), (i+165, name))
        self.assertTrue(self.art.tobytes() == build.atlas().tobytes())
        self.assertTrue(self.preview.tobytes() == build.swatches(self.art).tobytes())


if __name__ == "__main__":
    unittest.main()
