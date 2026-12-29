"""Build the twelve Revierwechsel tattoos, their studio colours and Lene Luv's poster."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from folio import Folio
from revier import freigang, fruehlicht, hochdruck

FIRST = 309
GROUPS = (
    ("Frühlicht", fruehlicht.SHEET),
    ("Hochdruck", hochdruck.SHEET),
    ("Freigang", freigang.SHEET),
)
book = Folio("revier", FIRST, GROUPS)
MOTIFS = book.motifs
atlas = book.atlas
catalogue = book.catalogue


def build():
    from revier.proof import overview
    book.build(__doc__, overview)


if __name__ == "__main__":
    build()
