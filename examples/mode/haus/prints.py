"""A framed studio print for each shop, repeated over the changing room seats."""

from PIL import Image, ImageDraw

from examples.cladding import open_box
from finishes import BRASS, FUND, HAVN, MILK, SEIDE, WIND


def patchwork():
    img = Image.new("RGB", (480, 300), MILK)
    draw = ImageDraw.Draw(img)
    draw.rectangle((0, 0, 176, 300), FUND.trim)
    draw.rectangle((176, 174, 480, 300), FUND.body)
    for i in range(0, 480, 14):
        draw.line((165, i, 165, i + 8), MILK, 3)
        draw.line((190 + i, 185, 198 + i, 185), MILK, 3)
    for x, y, r, colour in ((122, 161, 98, FUND.dark), (317, 128, 79, FUND.accent),
                            (405, 224, 52, FUND.trim)):
        draw.ellipse((x - r, y - r, x + r, y + r), colour)
        draw.ellipse((x - r + 8, y - r + 8, x + r - 8, y + r - 8), outline=MILK, width=3)
        for u in (-1, 1):
            for v in (-1, 1):
                a, b = x + u * r // 4, y + v * r // 4
                draw.ellipse((a - 7, b - 7, a + 7, b + 7), MILK)
    return img


def ridge():
    img = Image.new("RGB", (480, 300), "#9fc9bd")
    draw = ImageDraw.Draw(img)
    draw.ellipse((284, 23, 410, 149), WIND.accent)
    for x, y, colour in ((99, 86, "#60998a"), (411, 113, "#60998a"), (213, 41, WIND.body)):
        draw.polygon(((x - 154, 218), (x, y), (x + 154, 218)), colour)
        draw.polygon(((x - 46, y + (218 - y) * 0.3), (x, y),
                      (x + 46, y + (218 - y) * 0.3), (x + 8, y + 34), (x - 8, y + 52)), MILK)
    draw.rectangle((0, 215, 480, 300), "#649692")
    for i in range(5):
        draw.line((198 + i * 7, 227 + i * 13, 374 - i * 11, 227 + i * 13), MILK, 3)
    for x, y in ((4, 49), (65, 92), (118, 166), (162, 206), (419, 178), (474, 123)):
        draw.polygon(((x, y), (x - 67, 300), (x + 67, 300)), WIND.dark)
    return img


def silk():
    img = Image.new("RGB", (480, 300), MILK)
    draw = ImageDraw.Draw(img)
    draw.ellipse((94, 24, 344, 274), SEIDE.body)
    for x, y, r, angle, colour in ((158, 196, 126, 14, SEIDE.dark), (319, 202, 140, -16, BRASS),
                                    (228, 262, 115, -8, "#c58373")):
        box = (x - r, y - r, x + r, y + r)
        draw.line((x, y, 246, 326), SEIDE.dark, 4)
        draw.pieslice(box, 208 + angle, 332 + angle, colour)
        for a in range(214 + angle, 332 + angle, 10):
            draw.pieslice(box, a, a + 1, MILK)
    return img


def gallery():
    img = Image.new("RGB", (480, 300), HAVN.dark)
    draw = ImageDraw.Draw(img)
    draw.ellipse((41, 58, 335, 352), HAVN.trim)
    draw.ellipse((130, 102, 392, 364), HAVN.dark)
    draw.ellipse((298, 13, 423, 138), HAVN.accent)
    for i in range(12):
        draw.arc((123 + 8 * i, 166 + 6 * i, 461 - 8 * i, 482), 180, 360, HAVN.accent, 3)
    return img


def frame(m, design):
    """Stay within the 30 mm reveal between the plaster and the cross aisle."""
    painting = {FUND: patchwork, WIND: ridge, SEIDE: silk, HAVN: gallery}[design]
    art, mat = (1.2, 0.75), (1.284, 0.822)
    m.put(design.dark, open_box((1.335, 0.018, 0.87), at=(0, -0.009, 0.435), window=mat if m.near else art))
    if m.near:
        m.put(MILK, open_box((mat[0], 0.007, mat[1]), "+y", at=(0, -0.0215, 0.435), window=art))
    m.panel(painting, (0, -0.025 if m.near else -0.018, 0.435), *art)
    if m.fine:
        for z in (0.012, 0.858):
            m.box(design.accent, (0, -0.021, z), (1.335, 0.006, 0.024))
