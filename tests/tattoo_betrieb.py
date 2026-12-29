"""Check the three Fundstücke pages at their original catalogue boundary."""

import unittest

from tattoo_folio import FolioChecks
from betrieb import build


class TattooBetrieb(FolioChecks, unittest.TestCase):
    book = build.book
    first = 297
    order = (
        ("Wattfein", ["Klammerherz", "Wolkeneisen", "Trommelsee", "Sockenkomet"]),
        ("Glutmöwe", ["Glutrad", "Ofenwache", "Letztes Stück", "Schotenglück"]),
        ("Zweitfaden", ["Bandschnitt", "Stopfglück", "Tanzkarte", "Fingerhutstrauß"]),
    )


if __name__ == "__main__":
    unittest.main()
