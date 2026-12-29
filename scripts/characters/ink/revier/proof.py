"""Lene Luv's window print. Names, streets and type stay off the skin."""

from PIL import Image, ImageDraw, ImageFont

from betrieb.proof import heading
from flash import caption_font
from inkpen import CELL

NAVY, PAPER, BRICK, SEA, GOLD = "#112c35", "#fff3da", "#b43126", "#076c69", "#ffb838"
PLACES = (
    "Losflut", "Wache Westgrund", "Radio Nullwelle", "Wabengold",
    "Farnbogen", "Gratwind", "Gleishaken", "Sprühwerft",
    "Reststrom", "Kammwind", "Dünenversprechen", "Zolltor Bernstein",
)


def star(draw, x, y, radius, colour):
    """Mark the route with a compass needle and two short beams."""
    r, a = radius, radius//4
    draw.polygon(((x, y-r), (x+a, y-a), (x+r, y), (x+a, y+a), (x, y+r),
                  (x-a, y+a), (x-r, y), (x-a, y-a)), colour)
    for dx in (-r-7, r+7):
        draw.ellipse((x+dx-2, y-2, x+dx+2, y+2), colour)


def overview(art, groups, first):
    """Print the studio's exact cells at native resolution in page order."""
    page = Image.new("RGB", (1400, 1440), PAPER)
    draw = ImageDraw.Draw(page)
    face = caption_font()
    if not isinstance(face, ImageFont.FreeTypeFont):
        raise OSError("The optional proof needs Arial, DejaVu Sans or Liberation Sans")

    def label(x, y, text, size, colour=NAVY, anchor="mm", serif=False, limit=1200):
        font = heading(size) if serif else face.font_variant(size=size)
        if font.getlength(text) > limit:
            font = font.font_variant(size=int(size*limit/font.getlength(text)))
        draw.text((x, y), text, colour, font, anchor)

    draw.rectangle((18, 18, 1381, 1421), outline=NAVY, width=4)
    draw.rectangle((27, 27, 1372, 1412), outline=NAVY, width=1)
    label(57, 65, "LINDENHOLM     /     GASTSPIEL", 20, SEA, "lm")
    label(1343, 65, "ROLLENMODE     /     03", 20, SEA, "rm")
    star(draw, 700, 65, 17, BRICK)
    draw.line((55, 94, 1345, 94), NAVY, 2)
    label(53, 154, "Revierwechsel", 87, BRICK, "lm", True, 775)
    label(1340, 135, "Lene Luv", 40, NAVY, "rm", True)
    label(1340, 184, "Zeig mir, wo du warst.", 28, SEA, "rm")
    for row, (title, items) in enumerate(groups):
        top = 228+row*365
        colour = (SEA, BRICK, NAVY)[row]
        draw.rectangle((55, top, 1344, top+39), colour)
        label(75, top+20, f"SEITE  {36+row}", 17, PAPER, "lm")
        label(700, top+18, title, 26, PAPER, serif=True)
        label(1324, top+20, f"NR.  {first+row*4} – {first+row*4+3}", 17, PAPER, "rm")
        for column, (name, mm, _) in enumerate(items):
            i = row*4+column
            x, y = i%8*CELL, i//8*CELL
            tile = art.crop((x, y, x+CELL, y+CELL))
            cx = 217+322*column
            page.paste(tile, (cx-128, top+41), tile)
            label(cx, top+304, name, 25, NAVY, serif=True, limit=295)
            label(cx, top+338, f"{first+i}   /   {PLACES[i]}   /   {mm} mm", 18, colour, limit=296)
    draw.rectangle((55, 1323, 1344, 1386), NAVY)
    label(77, 1353, "Stich & Sturm   ·   Fischerweg", 23, PAPER, "lm", True, 550)
    star(draw, 700, 1354, 18, GOLD)
    label(1323, 1353, "Kaiweg   ·   Mohn & Tinte", 23, PAPER, "rm", True, 550)
    return page
