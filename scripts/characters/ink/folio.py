"""Pack a three-page studio collection without moving earlier saved designs."""

import argparse
from pathlib import Path

from PIL import Image

from atelier.build import swatches
from inkpen import CELL
from nocturne import render

ROOT = Path(__file__).resolve().parents[3]


class Folio:
    """The two-by-two pages share one texture and ten consecutive runs of previews."""

    def __init__(self, name, first, groups):
        if len(groups) != 3 or any(len(group) != 4 for _, group in groups):
            raise ValueError("Expected three pages of four designs")
        self.name = name
        self.first = first
        self.groups = groups
        self.motifs = [motif for _, group in groups for motif in group]

    def catalogue(self):
        """Keep names and initial sizes in the same order as the packed cells."""
        lines = ["return {"]
        for title, items in self.groups:
            names = ", ".join(f'"{name}"' for name, _, _ in items)
            sizes = ", ".join(str(size) for _, size, _ in items)
            lines.append(f'    {{ name = "{title}", motifs = {{')
            lines.append(f"        {names},")
            lines.append("    }, sizes = { " + sizes + " } },")
        return "\n".join(lines + ["}", ""])

    def atlas(self):
        """Resolve the art one cell at a time and leave the last four cells empty."""
        sheet = Image.new("RGBA", (8*CELL, 2*CELL))
        for i, (name, size, paint) in enumerate(self.motifs):
            tile = render(paint)
            left, top, right, bottom = tile.getbbox()
            if min(left, top, CELL-right, CELL-bottom) < 8 or not 12 <= size <= 1000:
                raise ValueError(f"{self.first+i} {name} has invalid margins or size: {tile.getbbox()}, {size} mm")
            sheet.paste(tile, (i%8*CELL, i//8*CELL))
        return sheet

    def build(self, description, overview):
        parser = argparse.ArgumentParser(description=description)
        parser.add_argument("--overview", type=Path, help="Print the studio poster with IDs and sizes")
        args = parser.parse_args()
        art = self.atlas()
        directory = ROOT / "assets/characters/ink"
        art.save(directory / f"{self.name}.png")
        swatches(art, len(self.motifs)).save(directory / f"{self.name}-swatches.png")
        catalogue = ROOT / f"games/linden/tattoos/{self.name}.lua"
        catalogue.write_text(self.catalogue(), encoding="utf-8")
        if args.overview:
            args.overview.parent.mkdir(parents=True, exist_ok=True)
            overview(art, self.groups, self.first).save(args.overview)
