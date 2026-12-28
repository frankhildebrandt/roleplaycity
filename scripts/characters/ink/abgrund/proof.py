"""Optional prints for checking the ordered catalogue and the repeat seams."""

from PIL import Image, ImageDraw, ImageFont

from flash import caption_font
from inkpen import CELL

INK, PAPER, RED = "#171822", "#f7efdf", "#9d3139"


def tile(art, index):
    x, y = index%8*CELL, index//8*CELL
    return art.crop((x, y, x+CELL, y+CELL))


def header(width, height, subtitle):
    """The shipped images are independent of any installed fonts."""
    face = caption_font()
    if not isinstance(face, ImageFont.FreeTypeFont):
        raise OSError("The optional proof needs Arial, DejaVu Sans or Liberation Sans")
    page = Image.new("RGB", (width, height), PAPER)
    draw = ImageDraw.Draw(page)
    draw.rectangle((0, 0, width, 97), INK)
    draw.text((34, 49), "LINDENHOLM   /   ABGRUND", PAPER, face.font_variant(size=34),
              anchor="lm", stroke_width=1)
    draw.text((width-30, 50), subtitle, PAPER, face.font_variant(size=19), anchor="rm")
    return page, draw, face


def overview(art, groups, first):
    """Keep the original aspect ratios and label the square preset, including its margins."""
    page, draw, face = header(1920, 2150, "100 MOTIVE     /     165 – 264     /     VOREINSTELLUNG IN MM")
    label = face.font_variant(size=16)
    group = face.font_variant(size=21)
    number = face.font_variant(size=15)
    for row, (title, items) in enumerate(groups):
        y = 110+row*202
        if row%2:
            draw.rectangle((0, y, page.width, y+201), "#ecdcc6")
        start = first+row*10
        draw.line((28, y+65, 71, y+65), RED, 4)
        draw.text((28, y+94), title, INK, group, anchor="lm", stroke_width=1)
        draw.text((28, y+125), f"{start} – {start+9}", RED, label, anchor="lm")
        for col, (name, size, _) in enumerate(items):
            i = row*10+col
            image = tile(art, i).resize((148, 148), Image.Resampling.LANCZOS)
            cx = 291+col*170
            page.paste(image, (cx-74, y+5), image)
            draw.text((cx, y+161), name, INK, label, anchor="mm")
            draw.text((cx, y+184), f"{first+i}   /   {size} mm", RED, number, anchor="mm")
    return page


def bands(art, motifs, first):
    """Crop at the same two sample boundaries used for a full turn around a limb."""
    strips = []
    for number in range(235, 245):
        name, _, _ = motifs[number-first]
        image = tile(art, number-first)
        _, top, _, bottom = image.getbbox()
        strips.append((number, name, image.crop((16, top-9, 240, bottom+9))))
    height = 121 + sum(strip.height+14 for _, _, strip in strips)
    page, draw, face = header(960, height, "ENDLOSBÄNDER     /     3 × 224 PIXEL")
    label = face.font_variant(size=19)
    y = 115
    for number, name, repeat in strips:
        h = repeat.height
        draw.text((28, y+h//2-13), name, INK, label, anchor="lm", stroke_width=1)
        draw.text((28, y+h//2+16), str(number), RED, label, anchor="lm")
        draw.rectangle((258, y, 929, y+h), "#e5b390" if number%2 else "#d49a75")
        for x in (258, 482, 706):
            page.paste(repeat, (x, y), repeat)
            draw.line((x, y, x, y+5), RED, 2)
        y += h+14
    return page


def scale(art, motifs, first):
    """Compare six flat ink footprints on one millimetre grid without resizing them to fit."""
    examples = ((182, 365), (185, 345), (165, 520), (207, 295), (226, 205), (263, 205))
    width = 145 + sum(space for _, space in examples)
    page, draw, face = header(width, 1200, "GRÖSSENVERGLEICH     /     SICHTBARE BREITE × HÖHE IN MM")
    label = face.font_variant(size=21)
    number = face.font_variant(size=19)
    base = 1080
    for mm in range(0, 1000, 100):
        y = base-mm
        draw.text((82, y), str(mm), INK, number, anchor="rm")
        draw.line((102, y, width-34, y), "#c7b9a6" if mm else INK, 2)
    x = 112
    for index, space in examples:
        name, size, _ = motifs[index-first]
        image = tile(art, index-first)
        image = image.crop(image.getbbox())
        w, h = round(image.width*size/CELL), round(image.height*size/CELL)
        cx = x+space//2
        image = image.resize((w, h), Image.Resampling.LANCZOS)
        page.paste(image, (cx-w//2, base-h), image)
        draw.text((cx, base+27), name, INK, label, anchor="mm", stroke_width=1)
        draw.text((cx, base+56), f"{w} × {h} mm", RED, label, anchor="mm")
        draw.text((cx, base+86), f"Nr. {index}   /   {size} mm", INK, number, anchor="mm")
        x += space
    return page
