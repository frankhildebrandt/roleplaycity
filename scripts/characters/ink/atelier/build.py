"""Build the 100 additional tattoo cells, ten pigment previews each and their Lua names."""

import argparse
import sys
from pathlib import Path

from PIL import Image

INK = Path(__file__).resolve().parents[1]
ROOT = INK.parents[2]
sys.path.insert(0, str(INK))

from atelier import abyss, flora, folklore, jewels, lettering, midnight, shadow, street, traditional, wildlife
from inkpen import CELL
from nocturne import render

# Order is part of the save format. The first entry follows Nocturne's last cell.
GROUPS = (
    ("Hautschmuck", jewels.SHEET),
    ("Tiefsee", abyss.SHEET),
    ("Inselsagen", folklore.SHEET),
    ("Wildnis", wildlife.SHEET),
    ("Straßenkunst", street.SHEET),
    ("Nachtclub", midnight.SHEET),
    ("Schattenwerk", shadow.SHEET),
    ("Tradition", traditional.SHEET),
    ("Herbarium", flora.SHEET),
    ("Schriftzüge", lettering.SHEET),
)
MOTIFS = [motif for _, group in GROUPS for motif in group]

# Nocturne keeps these local to swatches(). Check against its actual output in the tests.
DYES = (0x18202d, 0x101116, 0x186769, 0x174584, 0x92273c, 0x4d505d, 0x614086, 0x884a32)
SMALL = 96


def catalogue():
    """Keep the saved cell order and the menu groups together."""
    lines = ["return {"]
    for title, group in GROUPS:
        lines.append('    { name = "' + title + '", motifs = {')
        for start in (0, 5):
            names = ", ".join(f'"{name}"' for name, _ in group[start:start+5])
            lines.append(f"        {names},")
        lines.append("    } },")
    return "\n".join(lines + ["}", ""])


def atlas():
    """Resolve each drawing independently before packing it."""
    if len(GROUPS) != 10 or any(len(group) != 10 for _, group in GROUPS):
        raise ValueError("Expected 10 groups of 10 tattoos")
    result = Image.new("RGBA", (8*CELL, 13*CELL))
    for i, (name, paint) in enumerate(MOTIFS):
        tile = render(paint)
        left, top, right, bottom = tile.getbbox()
        if min(left, top, CELL-right, CELL-bottom) < 8:
            raise ValueError(f"{65+i} {name} has insufficient clearance at {tile.getbbox()}")
        result.paste(tile, (i%8*CELL, i//8*CELL))
    return result


def pigments(small):
    """Match Nocturne's eight ramps, then keep the original colour and its greyscale."""
    alpha = small.getchannel("A")
    grey = small.convert("RGB").convert("L", (0.25, 0.5, 0.25, 0))
    for colour in DYES:
        channels = []
        for shift in (16, 8, 0):
            dark = colour >> shift & 255
            channels.append(grey.point([round(dark+(205-dark)*v/255) for v in range(256)]))
        yield Image.merge("RGBA", (*channels, alpha))
    yield small
    yield Image.merge("RGBA", (grey, grey, grey, alpha))


def swatches(art, count=len(MOTIFS)):
    """Pack every dye consecutively, allowing a new dye to begin mid-row."""
    rows = (10*count+31)//32
    result = Image.new("RGBA", (32*SMALL, rows*SMALL))
    small = art.resize((8*SMALL, art.height//CELL*SMALL), Image.Resampling.LANCZOS)
    for dye, sheet in enumerate(pigments(small)):
        for i in range(count):
            x, y = i%8*SMALL, i//8*SMALL
            tile = sheet.crop((x, y, x+SMALL, y+SMALL))
            index = dye*count + i
            result.paste(tile, (index%32*SMALL, index//32*SMALL))
    return result


def build():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--overview", type=Path, help="Also print a numbered contact sheet to this PNG")
    args = parser.parse_args()
    art = atlas()
    directory = ROOT / "assets/characters/ink"
    art.save(directory / "atelier.png")
    swatches(art).save(directory / "atelier-swatches.png")
    (ROOT / "games/linden/tattoos/atelier.lua").write_text(catalogue(), encoding="utf-8")
    if args.overview:
        from atelier.proof import overview
        args.overview.parent.mkdir(parents=True, exist_ok=True)
        overview(art, GROUPS).save(args.overview)


if __name__ == "__main__":
    build()
