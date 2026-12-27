"""Rebuild the shared tattoo catalogue with python3 scripts/characters/ink/flash.py (Pillow 11.3+)."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

import bands
import blackwork
import botany
import harbour
import insects
import keepsakes
import ornaments
import river
import sea
import tree
import wildlife
from inkpen import CELL, render

ROOT = Path(__file__).resolve().parents[3]
ATLAS = ROOT / "assets/characters/ink/flash.png"
CATALOGUE = ROOT / "games/linden/tattoos/motifs.lua"
OVERVIEW = ROOT / "build-next-flash/overview.png"

# Array positions are saved tattoo IDs. Keep this order across rebuilds.
MOTIFS = (
    ("Hafenanker", harbour.anchor),
    ("Sturmschwalbe", sea.swallow),
    ("Leuchtfeuer", harbour.lighthouse),
    ("Windrose", harbour.compass),
    ("Hafenrose", blackwork.rose),
    ("Großsegler", harbour.schooner),
    ("Flammenherz", blackwork.heart),
    ("Wellenband", bands.waves),
    ("Pottwal", sea.whale),
    ("Seemannsdolch", blackwork.dagger),
    ("Krake", sea.octopus),
    ("Flaschenpost", keepsakes.bottle),
    ("Seepferdchen", sea.seahorse),
    ("Sturmlaterne", keepsakes.lantern),
    ("Kreuzknoten", bands.knot),
    ("Flügelkrone", blackwork.crown),
    ("Klatschmohn", botany.poppy),
    ("Mondfalter", insects.moth),
    ("Farnwedel", botany.fern),
    ("Blütenstern", ornaments.rosette),
    ("Rotfuchs", wildlife.fox),
    ("Ginkgo", botany.ginkgo),
    ("Libelle", insects.dragonfly),
    ("Efeuband", bands.ivy),
    ("Kranich", wildlife.crane),
    ("Sternensichel", ornaments.crescent),
    ("Ringelnatter", river.snake),
    ("Bergkristall", ornaments.quartz),
    ("Schleierkoi", river.koi),
    ("Lotusblüte", ornaments.lotus),
    ("Mondphasen", bands.moons),
    ("Lebensbaum", tree.tree),
)


def catalogue():
    """Export a dense Lua array in exactly the same order as the texture cells."""
    names = "".join(f'    "{name}",\n' for name, _ in MOTIFS)
    return "return {\n" + names + "}\n"


def atlas():
    """Keep RGB white even under zero alpha to avoid fringes during interpolation."""
    image = Image.new("RGBA", (8*CELL, 4*CELL), "white")
    alpha = Image.new("L", image.size)
    for index, (name, motif) in enumerate(MOTIFS):
        mask = render(motif)
        bounds = mask.getbbox()
        if not bounds:
            raise ValueError(f"{name} has no ink")
        left, top, right, bottom = bounds
        if min(left, top, CELL-right, CELL-bottom) < 8:
            raise ValueError(f"{name} needs at least eight pixels of clear space")
        alpha.paste(mask, (CELL*(index % 8), CELL*(index // 8)))
    image.putalpha(alpha)
    return image


def caption_font():
    """Use a local face with German glyphs on the proof sheet only."""
    for face in ("Arial.ttf", "DejaVuSans.ttf", "LiberationSans-Regular.ttf"):
        try:
            return ImageFont.truetype(face, 19)
        except OSError:
            continue
    return ImageFont.load_default_imagefont()


def overview(image):
    """Print the shipped coverage at native resolution in dark ink on warm paper."""
    ink, accent = "#1c2123", "#924733"
    sheet = Image.new("RGB", (8*CELL+64, 1360), "#faf6ec")
    draw = ImageDraw.Draw(sheet)
    title = ImageFont.load_default(size=30)
    label = caption_font()
    for y, studio in ((42, "STICH & STURM"), (712, "MOHN & TINTE")):
        draw.text((48, y), studio, ink, title, anchor="lm", stroke_width=1)
        draw.line((347, y, sheet.width-48, y), accent, 2)
    for index, (name, _) in enumerate(MOTIFS):
        row, col = divmod(index, 8)
        x, y = col*CELL, row*CELL
        mask = image.crop((x, y, x+CELL, y+CELL)).getchannel("A")
        left, top = x+32, 82 + 296*row + 78*(row//2)
        sheet.paste(ink, (left, top, left+CELL, top+CELL), mask)
        draw.text((left+128, top+268), f"{index+1:02}   {name}", accent, label, anchor="mm")
    return sheet


if __name__ == "__main__":
    art = atlas()
    for path in (ATLAS, CATALOGUE, OVERVIEW):
        path.parent.mkdir(parents=True, exist_ok=True)
    art.save(ATLAS, optimize=True)
    CATALOGUE.write_text(catalogue(), encoding="utf-8")
    overview(art).save(OVERVIEW)
