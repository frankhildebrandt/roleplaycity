"""Build the three Fundstücke pages, their ten studio pigments and the numbered proof."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from betrieb import glutmoewe, wattfein, zweitfaden
from folio import Folio

FIRST = 297
GROUPS = (
    ("Wattfein", wattfein.SHEET),
    ("Glutmöwe", glutmoewe.SHEET),
    ("Zweitfaden", zweitfaden.SHEET),
)
book = Folio("betrieb", FIRST, GROUPS)
MOTIFS = book.motifs
atlas = book.atlas
catalogue = book.catalogue


def build():
    from betrieb.proof import overview
    book.build(__doc__, overview)


if __name__ == "__main__":
    build()
