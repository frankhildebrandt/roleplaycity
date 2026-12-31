"""Build the Kupferstille line engravings, their studio previews and Lua catalogue."""

import argparse
import sys
from pathlib import Path

from PIL import Image

INK = Path(__file__).resolve().parents[1]
ROOT = INK.parents[2]
sys.path.insert(0, str(INK))

from atelier.build import SMALL, pigments
from kupferstille import cuffs, garden, plumage, suites, visages, works
from kupferstille.burin import SIDE, render

# Saved placements refer to these drawings by their position. Append only.
FIRST = 321
GROUPS = (
    ("Stille Gesichter", visages.SHEET),
    ("Feder & Falter", plumage.SHEET),
    ("Reif & Kette", cuffs.SHEET),
    ("Werk & Hafen", works.SHEET),
    ("Garten & Gestirn", garden.SHEET),
    ("Große Platten", suites.SHEET),
)
MOTIFS = [motif for _, group in GROUPS for motif in group]
COLUMNS, ROWS = 8, 8
INKED = 8  # Same near-black as EngravedSheet::ink.


def catalogue():
    """Names and millimetre presets in the order of the packed cells."""
    lines = ["return {"]
    for title, items in GROUPS:
        lines.append(f'    {{ name = "{title}", motifs = {{')
        for start in (0, 5):
            names = ", ".join(f'"{name}"' for name, _, _ in items[start:start+5])
            lines.append(f"        {names},")
        sizes = ", ".join(str(size) for _, size, _ in items)
        lines.append("    }, sizes = { " + sizes + " } },")
    return "\n".join(lines + ["}", ""])


def atlas():
    """One byte of coverage per pixel. The last four cells stay empty."""
    sheet = Image.new("L", (COLUMNS*SIDE, ROWS*SIDE))
    for i, (name, size, paint) in enumerate(MOTIFS):
        tile = render(paint, size)
        left, top, right, bottom = tile.getbbox()
        if min(left, top, SIDE-right, SIDE-bottom) < 16 or not 12 <= size <= 1000:
            raise ValueError(f"{FIRST+i} {name} has invalid margins or size: {tile.getbbox()}, {size} mm")
        sheet.paste(tile, (i % COLUMNS*SIDE, i//COLUMNS*SIDE))
    return sheet


def heavier(size):
    """Press harder for the previews, where a whole sleeve shrinks to 96 pixels."""
    return min(2.4, max(1, .30*size/SMALL))


def swatches():
    """All ten inks in consecutive runs, with 32 previews per row."""
    count = len(MOTIFS)
    strip = Image.new("RGBA", (count*SMALL, SMALL))
    for i, (_, size, paint) in enumerate(MOTIFS):
        alpha = render(paint, size, heavier(size)).resize((SMALL, SMALL), Image.Resampling.LANCZOS)
        tile = Image.new("RGBA", (SMALL, SMALL), (INKED, INKED, INKED, 0))
        tile.putalpha(alpha)
        strip.paste(tile, (i*SMALL, 0))
    sheet = Image.new("RGBA", (32*SMALL, (10*count+31)//32*SMALL))
    for dye, row in enumerate(pigments(strip)):
        for i in range(count):
            index = dye*count+i
            sheet.paste(row.crop((i*SMALL, 0, (i+1)*SMALL, SMALL)), (index % 32*SMALL, index//32*SMALL))
    return sheet


def build():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--overview", type=Path, help="Print all six pages with numbers and sizes")
    parser.add_argument("--bands", type=Path, help="Print two adjacent repeats of every cuff")
    args = parser.parse_args()
    art = atlas()
    directory = ROOT / "assets/characters/ink"
    art.save(directory / "kupferstille.png", optimize=True)
    swatches().save(directory / "kupferstille-swatches.png")
    (ROOT / "games/linden/tattoos/kupferstille.lua").write_text(catalogue(), encoding="utf-8")
    if args.overview or args.bands:
        from kupferstille import proof
        for path, draw in ((args.overview, proof.overview), (args.bands, proof.bands)):
            if path:
                path.parent.mkdir(parents=True, exist_ok=True)
                draw(art, GROUPS, FIRST).save(path)


if __name__ == "__main__":
    build()
