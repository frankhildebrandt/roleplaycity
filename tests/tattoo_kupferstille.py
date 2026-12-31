"""Check the Kupferstille catalogue, line weights and joins against the shipped sheets and all earlier designs."""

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
from betrieb import build as betrieb
from kupferstille import build
from revier import build as revier
from schicht import build as schicht

# Lock each persisted ID, its title and its start size independently of the drawing modules.
ORDER = (
    ("Stille Gesichter", "Gezeitenkönigin Laternenfrau Distelbraut Falterschlaf Segelhaar "
     "Lagunenmaske Bruchstunde Kompassblick Sonnenhand Fadenspiel", (230, 230, 225, 215, 235, 180, 190, 165, 160, 175)),
    ("Feder & Falter", "Tintenkiel Schleiereule Federbund Nadelkolibri Vogelzug "
     "Schilfreiher Einflügel Nestwärme Zikade Hirschkäfer", (175, 225, 185, 180, 150, 230, 235, 170, 150, 150)),
    ("Reif & Kette", "Kordelreif Perlenreif Rankenreif Säulenreif Räderreif "
     "Wogenreif Federreif Spitzenreif Muschelkette Mondgehänge", (210, 220, 230, 255, 230, 215, 235, 220, 275, 205)),
    ("Werk & Hafen", "Unruh Verlorene_Zeiger Räderfall Sextant Westmolenlicht "
     "Giebelzeile Schneckentreppe Kupferhelm Drahtseil Trichterlied", (190, 185, 200, 185, 215, 240, 170, 185, 215, 185)),
    ("Garten & Gestirn", "Mohnkapseln Hagebutten Engelwurz Artischocke Hasensprung "
     "Schneckenhaus Mondleiter Sternkarte Kometenschweif Funkenstreu", (195, 195, 215, 175, 190, 170, 190, 215, 175, 110)),
    ("Große Platten", "Gezeitenarm Uhrmacherarm Schulterharnisch Nachtmutter Efeusäule "
     "Kettenhand Schlüsselbeinzweig Blauregenfall Rückgratlampe Mastbein",
     (600, 590, 290, 295, 265, 160, 330, 380, 510, 900)),
)
BANDS = range(341, 349)
SIDE = 512


class TattooKupferstille(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.art = Image.open(ASSETS / "kupferstille.png")
        cls.addClassCleanup(cls.art.close)
        cls.preview = Image.open(ASSETS / "kupferstille-swatches.png")
        cls.addClassCleanup(cls.preview.close)
        cls.sizes = [size for _, _, sizes in ORDER for size in sizes]

    def test_catalogue(self):
        lua = (ROOT / "games/linden/tattoos/kupferstille.lua").read_text(encoding="utf-8")
        self.assertEqual(lua, build.catalogue())
        self.assertEqual(build.FIRST, 321)
        self.assertEqual(len(build.GROUPS), len(ORDER))
        books = (flash, nocturne, atelier, abgrund, schicht, betrieb, revier)
        names = {name for book in books for name, *_ in book.MOTIFS}
        self.assertEqual(len(names), 320)
        for (page, group), (title, order, sizes) in zip(build.GROUPS, ORDER):
            self.assertEqual(page, title)
            self.assertEqual([(name, mm) for name, mm, _ in group],
                             list(zip((s.replace("_", " ") for s in order.split()), sizes)))
            for name, _, _ in group:
                self.assertNotIn(name, names)
                self.assertLessEqual(len(name), 18, name)
                names.add(name)
        self.assertEqual(len(names), 380)

    def test_shapes(self):
        """No drawing may repeat an older one or a neighbour, not even mirrored."""
        masks = []
        for book, count in (("flash", 32), ("nocturne", 32), ("atelier", 100), ("abgrund", 100),
                            ("schicht", 32), ("betrieb", 12), ("revier", 12)):
            with Image.open(ASSETS / (book + ".png")) as old:
                masks.extend(silhouette(cell(old, i)) for i in range(count))
        for i in range(60):
            tile = cell(self.art, i, SIDE)
            left, top, right, bottom = tile.getbbox()
            self.assertGreaterEqual(min(left, top, SIDE-right, SIDE-bottom), 16, i+321)
            mask = tile.crop((left, top, right, bottom)).resize((32, 32), Image.Resampling.BOX)
            for view in (mask, ImageOps.mirror(mask)):
                for previous, other in enumerate(masks, 1):
                    delta = ImageChops.difference(view, other)
                    self.assertGreater(ImageStat.Stat(delta).mean[0], 10, (previous, i+321))
            masks.append(mask)
        for i in range(60, 64):
            self.assertIsNone(cell(self.art, i, SIDE).getbbox())

    def test_lines(self):
        """Free skin around the lines, and strokes which stay dark on 1.4 mm skin texels."""
        for i, size in enumerate(self.sizes):
            tile = cell(self.art, i, SIDE)
            free = tile.crop(tile.getbbox())
            self.assertLess(ImageStat.Stat(free).mean[0]/255, .42, i+321)
            side = round(size/1.4)
            texels = tile.resize((side, side), Image.Resampling.BOX).histogram()
            covered, dark = sum(texels[64:]), sum(texels[150:])
            self.assertGreater(dark/covered, .42, (i+321, dark/covered))

    def test_bands(self):
        """The renderer samples columns 32 to 479. One period further the drawing starts again."""
        for number in BANDS:
            tile = cell(self.art, number-321, SIDE)
            # The generator leaves twelve pixels of bleed beyond both joins, then empty paper.
            for inner, outer in (((468, 0, 479, SIDE), (20, 0, 31, SIDE)), ((32, 0, 43, SIDE), (480, 0, 491, SIDE))):
                delta = ImageChops.difference(tile.crop(inner), tile.crop(outer))
                self.assertLessEqual(delta.crop((1, 0, 10, SIDE)).getextrema()[1], 2, (number, inner))

    def test_colours(self):
        """Every ink must show on five skin tones at the 32 pixels of the smallest page.

        On the darkest one, thin lines in petrol, slate, violet or sienna have too little contrast at that size.
        """
        for i in range(600):
            dye, index = divmod(i, 60)
            tile = cell(self.preview, i, 96)
            for skin in SKINS[:5] if dye in (2, 5, 6, 7) else SKINS:
                delta = contrast(tile, skin)
                self.assertGreater(sum(delta[8:]), 48, (index+321, dye+1, hex(skin)))

    def test_rebuild(self):
        for sheet, mode, size in ((self.art, "L", (4096, 4096)), (self.preview, "RGBA", (3072, 1824))):
            self.assertEqual((sheet.format, sheet.mode, sheet.size), ("PNG", mode, size))
        self.assertTrue(self.art.tobytes() == build.atlas().tobytes())
        self.assertTrue(self.preview.tobytes() == build.swatches().tobytes())


if __name__ == "__main__":
    unittest.main()
