"""Optional print of the original pigments in the order shown at both studios."""

from PIL import Image, ImageDraw, ImageFont

from flash import caption_font
from inkpen import CELL


def overview(art, groups, first):
    """Separate the two roles on each page without changing the size of the tiles."""
    face = caption_font()
    if not isinstance(face, ImageFont.FreeTypeFont):
        raise OSError("The optional proof needs Arial, DejaVu Sans or Liberation Sans")
    ink, paper, rust = "#16252c", "#faf1e1", "#9d3139"
    page = Image.new("RGB", (1920, 1252), paper)
    draw = ImageDraw.Draw(page)

    def label(x, y, text, size, colour, anchor="lm", bold=False):
        draw.text((x, y), text, colour, face.font_variant(size=size), anchor=anchor, stroke_width=int(bold))

    draw.rectangle((0, 0, page.width, 115), ink)
    label(42, 42, "SCHICHTWECHSEL", 41, paper, bold=True)
    label(44, 86, "LINDENHOLM     /     ROLLENMODE  01", 18, "#99ddcb")
    label(1876, 48, "STICH & STURM    +    MOHN & TINTE", 21, paper, "rm")
    label(1876, 84, "32 MOTIVE     /     265 – 296     /     KACHELGRÖSSE IN MM", 16, "#99ddcb", "rm")
    for row, (title, items) in enumerate(groups):
        top = 116+row*284
        if row%2:
            draw.rectangle((0, top, page.width, top+283), "#efe1cc")
        draw.line((42, top+90, 92, top+90), rust, 5)
        label(42, top+125, title, 23, ink, bold=True)
        label(42, top+161, f"Seite {29+row} / 32", 17, rust)
        draw.line((1060, top+29, 1060, top+253), "#d8c6ae", 2)
        for col, (name, size, _) in enumerate(items):
            cx = 316+col*208+int(col >= 4)*32
            box = (col*CELL, row*CELL, (col+1)*CELL, (row+1)*CELL)
            tile = art.crop(box).resize((190, 190), Image.Resampling.LANCZOS)
            page.paste(tile, (cx-95, top+12), tile)
            label(cx, top+220, name, 20, ink, "mm")
            label(cx, top+249, f"{first+row*8+col}   /   {size} mm", 16, rust, "mm")
    return page
