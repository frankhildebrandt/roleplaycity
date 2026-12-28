"""Build the Abgrund tattoo atlas, pigment previews and size-aware Lua catalogue."""

import argparse
import sys
from pathlib import Path

from PIL import Image

INK = Path(__file__).resolve().parents[1]
ROOT = INK.parents[2]
sys.path.insert(0, str(INK))

from abgrund import (backs, bindings, calves, claws, collars, defiance, descent, flanks, forearms, inferno,
                     joints, lettering, ribs, roundels, rounds, shins, sleeves, sternum, strides, wrist)
from atelier.build import swatches
from inkpen import CELL
from nocturne import render

# Save data refers to these drawings by their position, beginning at ID 165.
FIRST = 165
GROUPS = (
    ("Rückenstücke", backs.SHEET + inferno.SHEET),
    ("Ganzes Bein", strides.SHEET + descent.SHEET),
    ("Ganzer Arm", sleeves.SHEET + claws.SHEET),
    ("Brust & Kragen", collars.SHEET + sternum.SHEET),
    ("Rippen", ribs.SHEET + flanks.SHEET),
    ("Waden", calves.SHEET + shins.SHEET),
    ("Unterarme", forearms.SHEET + wrist.SHEET),
    ("Endlosbänder", bindings.SHEET + rounds.SHEET),
    ("Gelenke", joints.SHEET + roundels.SHEET),
    ("Klartext", defiance.SHEET + lettering.SHEET),
)
MOTIFS = [motif for _, group in GROUPS for motif in group]


def catalogue():
    """Pair every drawing with its preset in millimetres, in the same order as the atlas."""
    lines = ["return {"]
    for title, group in GROUPS:
        lines.append('    { name = "' + title + '", motifs = {')
        for start in (0, 5):
            names = ", ".join(f'"{name}"' for name, _, _ in group[start:start+5])
            lines.append(f"        {names},")
        sizes = ", ".join(str(size) for _, size, _ in group)
        lines.append("    }, sizes = { " + sizes + " } },")
    return "\n".join(lines + ["}", ""])


def atlas():
    """Resolve each illustration separately to keep the empty margins free of bleed."""
    if len(GROUPS) != 10 or any(len(group) != 10 for _, group in GROUPS):
        raise ValueError("Expected 10 groups of 10 tattoos")
    art = Image.new("RGBA", (8*CELL, 13*CELL))
    for i, (name, size, paint) in enumerate(MOTIFS):
        if not 1 <= size <= 1000:
            raise ValueError(f"{FIRST+i} {name} has an invalid preset of {size} mm")
        tile = render(paint)
        left, top, right, bottom = tile.getbbox()
        if min(left, top, CELL-right, CELL-bottom) < 8:
            raise ValueError(f"{FIRST+i} {name} has insufficient clearance at {tile.getbbox()}")
        art.paste(tile, (i%8*CELL, i//8*CELL))
    return art


def build():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--overview", type=Path, help="Print a numbered contact sheet with sizes")
    parser.add_argument("--bands", type=Path, help="Print three adjacent copies of each continuous band")
    parser.add_argument("--scale", type=Path, help="Compare six examples on a shared millimetre grid")
    args = parser.parse_args()
    art = atlas()
    directory = ROOT / "assets/characters/ink"
    art.save(directory / "abgrund.png")
    swatches(art).save(directory / "abgrund-swatches.png")
    (ROOT / "games/linden/tattoos/abgrund.lua").write_text(catalogue(), encoding="utf-8")
    if args.overview or args.bands or args.scale:
        from abgrund import proof
        for path, draw, entries in ((args.overview, proof.overview, GROUPS), (args.bands, proof.bands, MOTIFS),
                                    (args.scale, proof.scale, MOTIFS)):
            if path:
                path.parent.mkdir(parents=True, exist_ok=True)
                draw(art, entries, FIRST).save(path)


if __name__ == "__main__":
    build()
