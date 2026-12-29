"""Check the real Fundstücke captures and print all twelve placements on each adult rig."""

from PIL import Image

from tattoo_folio_pixels import ASSETS, Captures
from betrieb.build import book


if __name__ == "__main__":
    with Image.open(ASSETS / "betrieb.png") as atlas:
        for rig in (1, 2):
            session = Captures(book, rig)
            session.controls(atlas, 299)
            session.compare(atlas, "FUNDSTÜCKE", (303, 307))
    print("PASS 24 studio placements, orientation, clothing, strength, size, position, greyscale and replay")
