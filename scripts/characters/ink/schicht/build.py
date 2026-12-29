"""Build the Schichtwechsel tattoo sheet, studio swatches and Lua catalogue."""

import argparse
import sys
from pathlib import Path

from PIL import Image

INK = Path(__file__).resolve().parents[1]
ROOT = INK.parents[2]
sys.path.insert(0, str(INK))

from atelier.build import SMALL, pigments
from inkpen import CELL
from nocturne import render
from schicht import block, club, dock, lodge, punk, shop, trade, worn

# Appending to the catalogue preserves every existing saved placement.
FIRST = 265
GROUPS = (
    ("Werft & Werk", dock.SHEET + shop.SHEET),
    ("Flickwerk", punk.SHEET + worn.SHEET),
    ("Kiezgeschäfte", block.SHEET + trade.SHEET),
    ("Nachtloge", club.SHEET + lodge.SHEET),
)
MOTIFS = [motif for _, group in GROUPS for motif in group]


def catalogue():
    """Keep the two rows of every studio page together with their millimetre presets."""
    lines = ["return {"]
    for title, items in GROUPS:
        lines.append('    { name = "' + title + '", motifs = {')
        for start in (0, 4):
            names = ", ".join(f'"{name}"' for name, _, _ in items[start:start+4])
            lines.append(f"        {names},")
        sizes = ", ".join(str(size) for _, size, _ in items)
        lines.append("    }, sizes = { " + sizes + " } },")
    return "\n".join(lines + ["}", ""])


def atlas():
    """Resolve each illustration on a separate canvas before combining the four pages."""
    if len(GROUPS) != 4 or any(len(group) != 8 for _, group in GROUPS):
        raise ValueError("Expected four pages of eight designs")
    sheet = Image.new("RGBA", (8*CELL, 4*CELL))
    for i, (name, size, paint) in enumerate(MOTIFS):
        tile = render(paint)
        left, top, right, bottom = tile.getbbox()
        if min(left, top, CELL-right, CELL-bottom) < 8 or not 12 <= size <= 1000:
            raise ValueError(f"{FIRST+i} {name} has invalid margins or size: {tile.getbbox()}, {size} mm")
        sheet.paste(tile, (i%8*CELL, i//8*CELL))
    return sheet


def swatches(art):
    """Put all 32 designs in one row for each of the ten existing pigment modes."""
    small = art.resize((8*SMALL, 4*SMALL), Image.Resampling.LANCZOS)
    strip = Image.new("RGBA", (32*SMALL, SMALL))
    for i in range(4):
        strip.paste(small.crop((0, i*SMALL, small.width, (i+1)*SMALL)), (i*small.width, 0))
    sheet = Image.new("RGBA", (strip.width, 10*SMALL))
    for i, row in enumerate(pigments(strip)):
        sheet.paste(row, (0, i*SMALL))
    return sheet


def build():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--overview", type=Path, help="Print all four studio pages with numbers and sizes")
    args = parser.parse_args()
    art = atlas()
    directory = ROOT / "assets/characters/ink"
    art.save(directory / "schicht.png")
    swatches(art).save(directory / "schicht-swatches.png")
    (ROOT / "games/linden/tattoos/schicht.lua").write_text(catalogue(), encoding="utf-8")
    if args.overview:
        from schicht.proof import overview
        args.overview.parent.mkdir(parents=True, exist_ok=True)
        overview(art, GROUPS, FIRST).save(args.overview)


if __name__ == "__main__":
    build()
