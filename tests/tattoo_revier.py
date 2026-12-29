"""Protect Revierwechsel IDs, all 120 previews and the small, faded studio silhouettes."""

import unittest

from tattoo_folio import FolioChecks
from tattoo_atelier import SKINS, cell, contrast

from betrieb import build as betrieb
from revier import build


class TattooRevier(FolioChecks, unittest.TestCase):
    book = build.book
    first = 309
    previous = {**FolioChecks.previous, "betrieb": betrieb}
    order = (
        ("Frühlicht", ["Los 07", "Heimholer", "Funkspuk", "Wachsschlüssel"]),
        ("Hochdruck", ["Doppelrolle", "Gratfänger", "Nach dem Gong", "Neunter Arm"]),
        ("Freigang", ["Kabelbiss", "Finnenflug", "Dünenbund", "Blindfracht"]),
    )

    def test_initial_sizes(self):
        """Lock the dimensions fitted on both rigs, including the transparent margin."""
        self.assertEqual([mm for _, mm, _ in self.book.motifs], [
            114, 133, 135, 88, 162, 126, 104, 248, 135, 145, 65, 154,
        ])

    def test_faded_previews(self):
        """Measure remaining contrast at 32 pixels on every skin, including at 30% strength."""
        for i in range(120):
            dye, index = divmod(i, 12)
            tile = cell(self.preview, i, 96)
            alpha = tile.getchannel("A")
            for strength, minimum in ((50, 120), (30, 48)):
                tile.putalpha(alpha.point(lambda a: round(a*strength/100)))
                for skin in SKINS:
                    label = (self.first+index, dye+1, strength, hex(skin))
                    delta = contrast(tile, skin)
                    self.assertGreater(sum(delta[4:]), minimum, label)
                    if dye >= 8:
                        self.assertGreater(sum(delta[8:]), 128, label)


if __name__ == "__main__":
    unittest.main()
