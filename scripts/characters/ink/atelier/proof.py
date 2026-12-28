"""Optional numbered print for visual review. Fonts are used only on this sheet."""

from PIL import Image, ImageDraw, ImageFont

from flash import caption_font
from inkpen import CELL


def overview(art, groups):
    """Show exactly one row per category, in the same order as the game."""
    width, height = 1832, 2020
    paper, ink, clay = "#faf4e9", "#1a1b29", "#9d3d37"
    result = Image.new("RGB", (width, height), paper)
    draw = ImageDraw.Draw(result)
    face = caption_font()
    if not isinstance(face, ImageFont.FreeTypeFont):
        raise OSError("The optional proof needs Arial, DejaVu Sans or Liberation Sans")
    label = face.font_variant(size=16)
    group = face.font_variant(size=21)
    number = face.font_variant(size=14)
    draw.rectangle((0, 0, width, 97), ink)
    draw.text((34, 49), "LINDENHOLM   /   ATELIER", paper, face.font_variant(size=36),
              anchor="lm", stroke_width=1)
    draw.text((width-30, 49), "100 MOTIVE     •     65 – 164", paper, group, anchor="rm")
    for row, (title, items) in enumerate(groups):
        y = 110+row*189
        if row%2:
            draw.rectangle((0, y, width, y+188), "#f2e8d8")
        draw.line((30, y+61, 72, y+61), clay, 4)
        draw.text((30, y+89), title, ink, group, anchor="lm", stroke_width=1)
        draw.text((30, y+118), f"{65+row*10} – {74+row*10}", clay, label, anchor="lm")
        for col, (name, _) in enumerate(items):
            i = row*10 + col
            left, top = i%8*CELL, i//8*CELL
            tile = art.crop((left, top, left+CELL, top+CELL)).resize((138, 138), Image.Resampling.LANCZOS)
            cx = 278+col*162
            result.paste(tile, (cx-69, y+6), tile)
            draw.text((cx, y+151), name, ink, label, anchor="mm")
            draw.text((cx, y+173), str(i+65), clay, number, anchor="mm")
    return result
