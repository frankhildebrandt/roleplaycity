"""Optional prints: the six studio pages and the joins of the endless cuffs."""

from PIL import Image, ImageDraw, ImageFont

from flash import caption_font
from kupferstille.burin import SIDE

INK, PAPER, COPPER, RULE = "#1b1a1d", "#f4ecdf", "#9a5230", "#cdbda6"


def tile(art, index):
    x, y = index % 8*SIDE, index//8*SIDE
    return art.crop((x, y, x+SIDE, y+SIDE))


def header(width, height, subtitle):
    face = caption_font()
    if not isinstance(face, ImageFont.FreeTypeFont):
        raise OSError("The optional proof needs Arial, DejaVu Sans or Liberation Sans")
    page = Image.new("RGB", (width, height), PAPER)
    draw = ImageDraw.Draw(page)
    draw.text((40, 56), "KUPFERSTILLE", INK, face.font_variant(size=46), "lm")
    draw.text((width-40, 58), subtitle, COPPER, face.font_variant(size=22), "rm")
    draw.line((40, 98, width-40, 98), INK, 3)
    draw.line((40, 104, width-40, 104), INK, 1)
    return page, draw, face


def overview(art, groups, first):
    """Two rows of five for each page of the studio, at 288 pixels per design."""
    cell, line = 288, 346
    page, draw, face = header(80+10*cell, 130+len(groups)*(line+58), f"{sum(len(g) for _, g in groups)} MOTIVE   /   "
                              f"{first} – {first+59}   /   SEITENLÄNGE IN MM")
    index = 0
    for row, (title, items) in enumerate(groups):
        top = 122+row*(line+58)
        draw.text((40, top+24), title, INK, face.font_variant(size=28), "lm", stroke_width=1)
        draw.text((page.width-40, top+24), f"Seite {39+row}", COPPER, face.font_variant(size=20), "rm")
        draw.line((40, top+46, page.width-40, top+46), RULE, 1)
        for column, (name, size, _) in enumerate(items):
            x, y = 40+column*cell, top+50
            art_tile = tile(art, index).resize((cell-6, cell-6), Image.Resampling.LANCZOS)
            page.paste(INK, (x+3, y), art_tile)
            draw.text((x+cell//2, y+cell+8), name, INK, face.font_variant(size=20), "mm")
            draw.text((x+cell//2, y+cell+32), f"{first+index}   /   {size} mm", COPPER, face.font_variant(size=17), "mm")
            index += 1
    return page


def bands(art, groups, first):
    """Crop at the sample borders of the renderer and butt two repeats together."""
    items = [m for _, g in groups for m in g]
    page, draw, face = header(1240, 130+8*290, "ACHT REIFE   /   2 × 448 PIXEL")
    for k in range(8):
        index = 341-first+k
        strip = tile(art, index).crop((32, 120, 480, 392))
        y = 122+k*290
        draw.text((40, y+120), items[index][0], INK, face.font_variant(size=26), "lm")
        draw.text((40, y+154), str(341+k), COPPER, face.font_variant(size=20), "lm")
        for n in range(2):
            page.paste(INK, (304+n*448, y), strip)
        draw.line((752, y, 752, y+8), COPPER, 2)
    return page
