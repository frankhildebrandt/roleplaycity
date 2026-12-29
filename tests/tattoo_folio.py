"""Check the packed two-by-two pages against earlier sheets and the original pigment ramps."""

from PIL import Image, ImageChops, ImageOps, ImageStat

from tattoo_atelier import ASSETS, ROOT, SKINS, cell, contrast, silhouette

import flash
import nocturne
from abgrund import build as abgrund
from atelier import build as atelier
from schicht import build as schicht


class FolioChecks:
    previous = {
        "flash": flash, "nocturne": nocturne, "atelier": atelier, "abgrund": abgrund, "schicht": schicht,
    }

    @classmethod
    def setUpClass(cls):
        cls.art = Image.open(ASSETS / f"{cls.book.name}.png")
        cls.addClassCleanup(cls.art.close)
        cls.preview = Image.open(ASSETS / f"{cls.book.name}-swatches.png")
        cls.addClassCleanup(cls.preview.close)

    def test_catalogue(self):
        """Keep the saved ID order and printed names independent of the drawing modules."""
        lua = (ROOT / f"games/linden/tattoos/{self.book.name}.lua").read_text(encoding="utf-8")
        self.assertEqual(lua, self.book.catalogue())
        self.assertEqual(self.book.first, self.first)
        self.assertEqual(len(self.book.groups), len(self.order))
        names = {name for book in self.previous.values() for name, *_ in book.MOTIFS}
        for (page, group), (title, order) in zip(self.book.groups, self.order):
            self.assertEqual(page, title)
            self.assertEqual([name for name, _, _ in group], order)
            for name, mm, _ in group:
                self.assertNotIn(name, names)
                names.add(name)
                self.assertIs(type(mm), int, name)
                self.assertTrue(12 <= mm <= 1000, name)
        self.assertEqual(len(names), self.first+11)

    def test_rebuild_and_padding(self):
        """Verify the exact shipped pixels, including unused cells in both final rows."""
        for sheet, size, rows, columns, count in ((self.art, 256, 2, 8, 12), (self.preview, 96, 4, 32, 120)):
            self.assertEqual((sheet.format, sheet.mode), ("PNG", "RGBA"))
            self.assertEqual(sheet.size, (columns*size, rows*size))
            for i in range(count, rows*columns):
                self.assertFalse(any(cell(sheet, i, size).tobytes()), i)
        self.assertTrue(self.art.tobytes() == self.book.atlas().tobytes())
        self.assertTrue(self.preview.tobytes() == atelier.swatches(self.art, 12).tobytes())

    def test_silhouettes(self):
        """Ignore colour and scale when checking for repeats, including mirrored copies."""
        masks = []
        for key, book in self.previous.items():
            with Image.open(ASSETS / (key + ".png")) as old:
                masks.extend(silhouette(cell(old, i)) for i in range(len(book.MOTIFS)))
        for i in range(12):
            tile = cell(self.art, i)
            left, top, right, bottom = tile.getbbox()
            self.assertGreaterEqual(min(left, top, 256-right, 256-bottom), 8)
            alpha = tile.getchannel("A")
            self.assertGreater(alpha.histogram()[255], 6000, i+self.first)
            small = alpha.resize((32, 32), Image.Resampling.BOX)
            self.assertGreater(sum(small.histogram()[96:]), 120, i+self.first)
            mask = silhouette(tile)
            for view in (mask, ImageOps.mirror(mask)):
                for previous, other in enumerate(masks, 1):
                    delta = ImageChops.difference(view, other)
                    self.assertGreater(ImageStat.Stat(delta).mean[0], 10, (previous, i+self.first))
            masks.append(mask)

    def test_pigments(self):
        """Check all four preview rows against Nocturne and all six skin samples."""
        reference = nocturne.swatches(self.art.crop((0, 0, 2048, 1024)))
        for i in range(120):
            dye, index = divmod(i, 12)
            x = (index%8 + (8 if dye >= 8 else 0))*96
            y = (index//8 + dye%8*4)*96
            tile = cell(self.preview, i, 96)
            expected = reference.crop((x, y, x+96, y+96))
            self.assertTrue(tile.tobytes() == expected.tobytes(), (index+self.first, dye+1))
            for skin in SKINS:
                delta = contrast(tile, skin)
                self.assertGreater(sum(delta[8:]), 32, (index+self.first, dye+1, hex(skin)))
                if dye >= 8:
                    self.assertGreater(sum(delta[16:]), 100, (index+self.first, dye+1, hex(skin)))
