"""Lettering, papers and glazed ceramics for the Kuttermond service wing."""

from random import Random

from PIL import Image, ImageDraw, ImageOps

from artwork import coast
from brand import CREAM, GOLD, MINT, NAVY, RED, cutter, star, text, waves


def plaque(label):
    image = Image.new("RGB", (640, 172), NAVY)
    d = ImageDraw.Draw(image)
    text(d, 320, 84, label, 118, width=417)
    for x in (58, 582):
        star(d, x, 70, 29)
        waves(d, x - 41, 118, 82, 4, MINT, 4)
    return image


def tilework(floor):
    """Use a smaller repeating lozenge on the floor and a contrasting frieze on the wall."""
    rows, cols = (12 if floor else 6), 16
    image = Image.new("RGB", (cols * 40, rows * 40), "#717F7D")
    d = ImageDraw.Draw(image)
    for j in range(rows):
        for i in range(cols):
            x, y = 40 * i, 40 * j
            shade = (i + j) % 2
            color = ("#398588", "#32767A")[shade] if floor or j == 1 else ("#E5E5D4", "#D7E5D8")[shade]
            d.rectangle((x + 1, y + 1, x + 39, y + 39), fill=color)
            if floor or j == 1:
                size = 8 if floor else 15
                cx, cy = x + 20, y + 20
                d.polygon([(cx, cy - size), (cx + size, cy), (cx, cy + size), (cx - size, cy)],
                          fill=GOLD if j == 1 and not floor else CREAM)
    return image


def rota():
    image = Image.new("RGB", (632, 550), CREAM)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 631, 104), fill=NAVY)
    cutter(d, 89, 49, 49)
    text(d, 338, 52, "Schichtplan", 60)
    for col, label in enumerate(("TAG", "TRESEN", "SERVICE")):
        text(d, (81, 261, 485)[col], 149, label, 32, NAVY, "sans")
    for row, day in enumerate(("Mi", "Do", "Fr", "Sa", "So")):
        y = 219 + row * 67
        if row % 2 == 0:
            d.rectangle((21, y - 32, 610, y + 32), fill="#E4D7B3")
        text(d, 81, y, day, 39, NAVY)
        for x, name in ((261, "Enno" if row < 3 else "Mara"), (485, "Jule" if row % 2 else "Ole")):
            text(d, x, y, name, 41, "#285665", "script")
    return image


def order():
    image = Image.new("RGB", (424, 262), "#FAD076")
    d = ImageDraw.Draw(image)
    text(d, 212, 73, "Lieferung", 50, NAVY)
    text(d, 212, 139, "Freitag · 9 Uhr", 39, NAVY, "script")
    text(d, 212, 206, "3 Fässer Kaigold", 36, NAVY, "sans")
    return image


def noticeboard():
    """Print all papers on one cork surface. Red pins and the tray remain three-dimensional."""
    board = Image.new("RGB", (1104, 654), "#B66B39")
    d = ImageDraw.Draw(board)
    rng = Random(131)
    for _ in range(7500):
        x, y = rng.randrange(1104), rng.randrange(654)
        d.line((x, y, x + 3, y + 1), rng.choice(("#884C2B", "#D6915D")), width=2)
    board.paste(rota().resize((606, 528)), (37, 61))
    card = ImageOps.expand(coast().resize((346, 216)), (11, 10, 11, 24), CREAM)
    for paper, x, y, angle in ((card, 864, 213, -6), (order().resize((340, 210)), 807, 476, 4)):
        note = paper.convert("RGBA").rotate(angle, Image.Resampling.BICUBIC, expand=True)
        board.paste(note, (x - note.width // 2, y - note.height // 2), note)
    return board


def page(day, entries):
    image = Image.new("RGB", (304, 384), "#FFEBBD")
    d = ImageDraw.Draw(image)
    text(d, 152, 47, day, 37, NAVY)
    d.line((15, 79, 288, 79), fill=RED, width=4)
    for j in range(6):
        y = 105 + j * 47
        d.line((15, y + 22, 288, y + 22), fill="#B59D83", width=2)
        if j < len(entries):
            text(d, 21, y, entries[j], 23, NAVY, "script", "lm")
    return image


PAPERS = {
    "office": lambda: plaque("BÜRO"), "toilet": lambda: plaque("WC"),
    "mosaic": lambda: tilework(True), "glaze": lambda: tilework(False),
    "noticeboard": noticeboard,
    "book_left": lambda: page("Freitag", ("18 Uhr   Fischer", "19 Uhr   Segelclub", "20 Uhr   Skat")),
    "book_right": lambda: page("Samstag", ("17 Uhr   Hansen", "19 Uhr   Boßelrunde")),
}
