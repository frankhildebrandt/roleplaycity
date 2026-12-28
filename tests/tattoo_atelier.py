"""Check saved IDs, skin contrast and all ten tints without writing any files."""

import sys
import unittest
from pathlib import Path

from PIL import Image, ImageChops, ImageStat

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets/characters/ink"
sys.path.insert(0, str(ROOT / "scripts/characters/ink"))

import flash
import nocturne
from atelier import build

# Lock the association between each persisted ID and its title independently of the builder.
ORDER = (
    "Brustkette Sternenbahn Fächer Seidenband Spitzenborte Kamee Herzschlüssel Skarabäus Windspiel Lorbeer",
    "Mantarochen Leuchtqualle Meeresschildkröte Hammerhai Ammonit "
    "Feuerfisch Anglerfisch Schwertwal Hummer Korallenriff",
    "Sirene Westwind Feentor Seeschlange Geisterschiff Waldgeist Irrlicht Mondhase Robbenfee Wolkenmühle",
    "Kronenhirsch Leopard Eisvogel Widder Laubfrosch Wolfsruf Wildpferd Honigbiene Schuppentier Falke",
    "Kaimiezen Deckhunde Betonflotte Tunnelratten Hinterhof "
    "Sprühkrone Straßenschuhe Plattenteller Glückswurf Stadtklang",
    "Vampirkuss Schnürstiefel Rampenlicht Witwennetz Rosensarg "
    "Knochenhand Kellerbass Nietenband Porzellan Grätenpunk",
    "Armtribal Rückentribal Hüfttribal Sturmmaske Schultertribal "
    "Flankenfeuer Schuppenpanzer Nachtwald Sternkluft Blattschnitt",
    "Glücksbringer Sanduhr Hafenpost Sonnenkind Matrosin Schiffsglocke Teepause Kirschen Seebär Fernweh",
    "Pfingstrose Kirschzweig Orchidee Lavendel Pusteblume Calla Brombeere Kiefernzapfen Fliegenpilze Blütenkaktus",
    "Frei Moin Mut Ebbe_und_Flut Liebe Hier Ruhe Wild Glück Sturm",
)

# The six skin samples in games/linden/editor/catalog.lua.
SKINS = (0xf6d0b1, 0xe7b394, 0xd79c77, 0xb77652, 0x86563d, 0x603e30)


def cell(sheet, index, size=256):
    row, col = divmod(index, sheet.width//size)
    return sheet.crop((col*size, row*size, (col+1)*size, (row+1)*size))


def silhouette(tile):
    """Discard colour, position and scale so a resized copy still looks like a copy."""
    mask = tile.getchannel("A")
    return mask.crop(mask.getbbox()).resize((32, 32), Image.Resampling.BOX)


def contrast(tile, skin):
    """Approximate the renderer's light clamp on a uniformly lit skin patch."""
    rgb = tuple((skin >> shift) & 255 for shift in (16, 8, 0))
    factor = min(640, max(360, rgb[0]+2*rgb[1]+rgb[2]))/640
    result = Image.new("RGB", tile.size, rgb)
    result.paste(tile.convert("RGB").point(lambda v: v*factor), mask=tile.getchannel("A"))
    thumb = result.resize((32, 32), Image.Resampling.BOX)
    weights = (0.25, 0.5, 0.25, 0)
    bare = Image.new("RGB", thumb.size, rgb)
    return ImageChops.difference(thumb.convert("L", weights), bare.convert("L", weights)).histogram()


class TattooAtelier(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.art = Image.open(ASSETS / "atelier.png")
        cls.addClassCleanup(cls.art.close)
        cls.preview = Image.open(ASSETS / "atelier-swatches.png")
        cls.addClassCleanup(cls.preview.close)

    def test_catalogue(self):
        lua = (ROOT / "games/linden/tattoos/atelier.lua").read_text(encoding="utf-8")
        self.assertEqual(lua, build.catalogue())
        self.assertEqual(len(build.GROUPS), 10)
        self.assertEqual(len({name for name, _ in build.GROUPS}), 10)
        names = {name for name, _ in flash.MOTIFS + tuple(nocturne.MOTIFS)}
        for (_, group), order in zip(build.GROUPS, ORDER):
            self.assertEqual(len(group), 10)
            self.assertEqual([name for name, _ in group], [s.replace("_", " ") for s in order.split()])
            for name, _ in group:
                self.assertTrue(name.strip() == name and 0 < len(name) <= 18, name)
                self.assertNotIn(name, names)
                names.add(name)
        self.assertEqual(len(names), 164)

    def test_layout_and_padding(self):
        for sheet, size, grid, count in ((self.art, 256, (8, 13), 100), (self.preview, 96, (32, 32), 1000)):
            self.assertEqual((sheet.format, sheet.mode), ("PNG", "RGBA"))
            self.assertEqual(sheet.size, (grid[0]*size, grid[1]*size))
            for i in range(count, grid[0]*grid[1]):
                self.assertFalse(any(cell(sheet, i, size).tobytes()), i)

    def test_ink_and_clearance(self):
        for number in range(65, 165):
            with self.subTest(motif=number):
                mask = cell(self.art, number-65).getchannel("A")
                x, y, right, bottom = mask.getbbox()
                self.assertGreaterEqual(min(x, y, 256-right, 256-bottom), 8)
                hist = mask.histogram()
                self.assertGreater(hist[255], 4000)
                self.assertGreater(sum(hist[1:-1]), 600)
                small = mask.resize((32, 32), Image.Resampling.BOX)
                self.assertGreater(sum(small.histogram()[96:]), 96)

    def test_unique_silhouettes(self):
        masks = []
        for filename in ("flash.png", "nocturne.png"):
            with Image.open(ASSETS / filename) as old:
                masks.extend(silhouette(cell(old, i)) for i in range(32))
        for number in range(65, 165):
            mask = silhouette(cell(self.art, number-65))
            for previous, other in enumerate(masks, 1):
                diff = ImageChops.difference(mask, other)
                self.assertGreater(ImageStat.Stat(diff).mean[0], 5, (previous, number))
            masks.append(mask)

    def test_endless_bands(self):
        """Check the 224-pixel repeat, bilinear neighbours and a non-empty join."""
        for number in (65, 69, 122, 127, 131, 132):
            tile = cell(self.art, number-65)
            with self.subTest(motif=number):
                self.assertGreaterEqual(sum(tile.getpixel((16, y))[3] >= 128 for y in range(256)), 8)
                self.assertEqual(tile.crop((16, 0, 17, 256)).tobytes(), tile.crop((239, 0, 240, 256)).tobytes())
                self.assertEqual(tile.crop((10, 0, 22, 256)).tobytes(), tile.crop((234, 0, 246, 256)).tobytes())
        lace = cell(self.art, 69-65)
        repeat = lace.crop((16, 0, 72, 256)).tobytes()
        for x in (72, 128, 184):
            self.assertEqual(lace.crop((x, 0, x+56, 256)).tobytes(), repeat)

    def test_pigments(self):
        """Use the unmodified Nocturne builder as a reference, 32 drawings at a time."""
        for first in range(0, 100, 32):
            top = first//8*256
            reference = nocturne.swatches(self.art.crop((0, top, 2048, top+1024)))
            for i in range(min(32, 100-first)):
                for dye in range(1, 11):
                    x = (i%8 + (8 if dye >= 9 else 0))*96
                    y = (i//8 + (dye-1)%8*4)*96
                    expected = reference.crop((x, y, x+96, y+96))
                    actual = cell(self.preview, (dye-1)*100+first+i, 96)
                    self.assertTrue(expected.tobytes() == actual.tobytes(), (65+first+i, dye))
                    x, y, right, bottom = actual.getbbox()
                    self.assertGreaterEqual(min(x, y, 96-right, 96-bottom), 1, (65+first+i, dye))

    def test_skin_contrast(self):
        for i in range(1000):
            dye, index = divmod(i, 100)
            tile = cell(self.preview, i, 96)
            for skin in SKINS:
                delta = contrast(tile, skin)
                self.assertGreater(sum(delta[8:]), 32, (index+65, dye+1, hex(skin)))
                if dye+1 in (9, 10):
                    self.assertGreater(sum(delta[16:]), 100, (index+65, dye+1, hex(skin)))

    def test_rebuild(self):
        for i, (name, paint) in enumerate(build.MOTIFS):
            self.assertTrue(cell(self.art, i).tobytes() == nocturne.render(paint).tobytes(), (65+i, name))
        self.assertTrue(self.art.tobytes() == build.atlas().tobytes())
        self.assertTrue(self.preview.tobytes() == build.swatches(self.art).tobytes())


if __name__ == "__main__":
    unittest.main()
