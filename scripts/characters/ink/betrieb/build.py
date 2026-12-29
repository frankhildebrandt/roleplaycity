"""Build the three Fundstücke pages, their ten studio pigments and the numbered proof."""

import argparse
import sys
from pathlib import Path

from PIL import Image

INK = Path(__file__).resolve().parents[1]
ROOT = INK.parents[2]
sys.path.insert(0, str(INK))

from atelier.build import swatches
from betrieb import glutmoewe, wattfein, zweitfaden
from inkpen import CELL
from nocturne import render

# Save files identify a design by its position, independent of the page layout.
FIRST = 297
GROUPS = (
    ("Wattfein", wattfein.SHEET),
    ("Glutmöwe", glutmoewe.SHEET),
    ("Zweitfaden", zweitfaden.SHEET),
)
MOTIFS = [motif for _, group in GROUPS for motif in group]


def catalogue():
    """Write one two-by-two page per shop, including the initial sizes in millimetres."""
    lines = ["return {"]
    for title, items in GROUPS:
        names = ", ".join(f'"{name}"' for name, _, _ in items)
        sizes = ", ".join(str(size) for _, size, _ in items)
        lines.append(f'    {{ name = "{title}", motifs = {{')
        lines.append(f"        {names},")
        lines.append("    }, sizes = { " + sizes + " } },")
    return "\n".join(lines + ["}", ""])


def atlas():
    """Leave four transparent cells after the last drawing in the eight-column texture."""
    if len(GROUPS) != 3 or any(len(group) != 4 for _, group in GROUPS):
        raise ValueError("Expected three pages of four designs")
    sheet = Image.new("RGBA", (8*CELL, 2*CELL))
    for i, (name, size, paint) in enumerate(MOTIFS):
        tile = render(paint)
        left, top, right, bottom = tile.getbbox()
        if min(left, top, CELL-right, CELL-bottom) < 8 or not 12 <= size <= 1000:
            raise ValueError(f"{FIRST+i} {name} has invalid margins or size: {tile.getbbox()}, {size} mm")
        sheet.paste(tile, (i%8*CELL, i//8*CELL))
    return sheet


def build():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--overview", type=Path, help="Print the studio poster with IDs and sizes")
    args = parser.parse_args()
    art = atlas()
    directory = ROOT / "assets/characters/ink"
    art.save(directory / "betrieb.png")
    swatches(art, len(MOTIFS)).save(directory / "betrieb-swatches.png")
    (ROOT / "games/linden/tattoos/betrieb.lua").write_text(catalogue(), encoding="utf-8")
    if args.overview:
        from betrieb.proof import overview
        args.overview.parent.mkdir(parents=True, exist_ok=True)
        overview(art, GROUPS, FIRST).save(args.overview)


if __name__ == "__main__":
    build()
