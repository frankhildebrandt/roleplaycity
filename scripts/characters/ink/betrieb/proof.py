"""Print a shop-window sheet. Fonts and captions stay off the in-game textures."""

from PIL import Image, ImageDraw, ImageFont

from flash import caption_font
from inkpen import CELL

INK, PAPER, RED, TEAL = "#172e35", "#fcf2db", "#a63126", "#076c69"


def heading(size):
    """Use a locally installed display face for the optional print."""
    for name in ("Georgia Bold.ttf", "georgiab.ttf", "DejaVuSerif-Bold.ttf", "LiberationSerif-Bold.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            continue
    return caption_font().font_variant(size=size)


def overview(art, groups, first):
    """Show the actual game pixels in three rows, one for each shop window."""
    page = Image.new("RGB", (1400, 1300), PAPER)
    draw = ImageDraw.Draw(page)
    face = caption_font()
    if not isinstance(face, ImageFont.FreeTypeFont):
        raise OSError("The optional proof needs Arial, DejaVu Sans or Liberation Sans")

    def label(x, y, text, size, colour=INK, anchor="lm", serif=False, width=None):
        font = heading(size) if serif else face.font_variant(size=size)
        if width and font.getlength(text) > width:
            font = font.font_variant(size=int(size*width/font.getlength(text)))
        draw.text((x, y), text, colour, font, anchor=anchor)

    draw.rectangle((18, 18, 1381, 1281), outline=INK, width=3)
    draw.rectangle((27, 27, 1372, 1272), outline=INK, width=1)
    label(57, 68, "STICH & STURM     /     WESTHAFEN", 21, TEAL)
    label(1343, 68, "SÜDHAFEN     /     MOHN & TINTE", 21, TEAL, "rm")
    draw.line((58, 96, 1342, 96), INK, 2)
    label(55, 152, "Fundstücke", 83, RED, serif=True, width=540)
    label(1343, 142, "Was ist von deiner ersten Schicht geblieben?", 29, INK, "rm", True, 710)
    label(1343, 182, "ZWÖLF TÄTOWIERUNGEN AUS LINDENHOLM", 18, TEAL, "rm")
    for row, (title, items) in enumerate(groups):
        top = 218+row*322
        colour = (TEAL, RED, INK)[row]
        draw.line((58, top, 1342, top), INK, 2)
        label(58, top+100, ("WÄSCHEREI", "PIZZERIA", "SECONDHAND")[row], 18, colour)
        label(56, top+145, title, 36, INK, serif=True)
        draw.line((58, top+184, 116, top+184), colour, 6)
        label(58, top+216, f"Nr. {first+row*4} – {first+row*4+3}", 20, colour)
        for col, (name, size, _) in enumerate(items):
            i = row*4+col
            x, y = i%8*CELL, i//8*CELL
            tile = art.crop((x, y, x+CELL, y+CELL)).resize((224, 224), Image.Resampling.LANCZOS)
            cx = 433+col*263
            page.paste(tile, (cx-112, top+9), tile)
            label(cx, top+252, name, 23, INK, "mm", True, 244)
            label(cx, top+285, f"{first+i}    /    {size} mm", 18, colour, "mm")
    draw.line((58, 1184, 1342, 1184), INK, 2)
    label(58, 1226, "Fischerweg   ·   Kaiweg", 23, INK, serif=True)
    label(1343, 1226, "BEIDE STUDIOS     /     MOTIVBLATT  02", 18, TEAL, "rm")
    return page
