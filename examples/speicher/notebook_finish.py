"""Anodised blue-grey aluminium, worn keys and the existing Speicher 7 microphone."""

import numpy as np
from PIL import ImageDraw, ImageFont

from examples.speicher.notebook import KEYS
from examples.studio_props import Sheet, pixels
from signs import mark


def aluminium(sheet):
    """Brush the aluminium horizontally and polish the two palm rests through wear."""
    y, x = np.indices((512, 420))
    brush = np.rint(1.6*np.cos(1.7*y+.025*x)+1.4*np.sin(y*.75-.02*x))
    wear = np.rint(5*np.exp(-((abs(x-211)-115)**2/2250+(y-210)**2/980)))
    lid = y >= 264
    tone = brush+wear-25*lid
    sheet.rgb.paste(pixels([101, 116, 128]+tone[..., None]))
    sheet.orm.paste(pixels(np.stack([255+0*x, 114-5*wear+brush, 176+0*x], -1)))
    sheet.height.paste(pixels(128+brush))
    ink, finish, bump = map(ImageDraw.Draw, (sheet.rgb, sheet.orm, sheet.height))
    # A buried antenna seam, two service screws and the studio's enamel mic badge.
    ink.line((0, 291, 419, 291), "#354552")
    bump.line((0, 291, 419, 291), 86)
    for x in (43, 378):
        ink.ellipse((x-3, 480, x+3, 486), "#75818b", "#283039")
        ink.line((x-1, 484, x+1, 482), "#2c363c")
        bump.ellipse((x-3, 480, x+3, 486), 96)
    mark(ink, 211, 388, .26)
    finish.ellipse((185, 362, 237, 414), (251, 89, 39))
    bump.ellipse((185, 362, 237, 414), 164, 76)
    for x, y, w in ((37, 298, 11), (63, 490, 17), (329, 446, 6), (355, 458, 12), (360, 462, 4)):
        ink.line((x, y, x+w, y-2), "#71818a")
        bump.line((x, y, x+w, y-2), 91)


def legend(ink, font, x, y, label):
    """Supply the four missing German glyphs in the portable Pillow font."""
    colour = "#cfd2cd"
    if label == "ß":
        ink.line([(x-2, y+3), (x-2, y-2), (x-1, y-3), (x+1, y-3), (x+1, y-1),
                  (x, y), (x+2, y+1), (x+2, y+2), (x, y+2)], colour)
        return
    if label in ("Ä", "Ö", "Ü"):
        label = dict(Ä="A", Ö="O", Ü="U")[label]
        ink.point([(x-1, y-4), (x+1, y-4)], colour)
    ink.text((x, y), label, font=font, anchor="mm", fill=colour)


def keycaps(sheet):
    """Stagger alphanumeric rows, leaving space for the modifiers and a numeric pad."""
    ink, finish, bump = map(ImageDraw.Draw, (sheet.rgb, sheet.orm, sheet.height))
    ink.rectangle(KEYS, "#1a2026")
    finish.rectangle(KEYS, (158, 192, 0))
    bump.rectangle(KEYS, 55)
    font = ImageFont.load_default(size=7)
    rows = [
        ["esc", *[f"F{i}" for i in range(1, 13)], "-", "+", "o", "/", "*", "-"],
        [*list("^1234567890"), "ß", "'", ("<-", 2), "7", "8", "9", "+"],
        [("tab", 1.5), *list("QWERTZUIOPÜ"), ("+", 1.25), ("|", 1.25), "4", "5", "6", "-"],
        [("caps", 1.75), *list("ASDFGHJKLÖÄ"), ("enter", 2.25), "1", "2", "3", "="],
        [("shift", 2), *list("<YXCVBNM,.-"), ("shift", 2), ("0", 2), ".", "^"],
        ["fn", "ctrl", "alt", ("", 7), "alt", "ctrl", ("", 3), "<", "v", ">", "o"],
    ]
    for row, keys in enumerate(rows):
        unit = 0
        y = KEYS[1]+20*row+2
        for key in keys:
            label, size = key if isinstance(key, tuple) else (key, 1)
            x = KEYS[0]+round(18*unit)+1
            unit += size
            end = KEYS[0]+round(18*unit)-2
            key = x, y, end, y+15
            worn = label in ("", "A", "E", "R", "S", "N", "enter", "<-")
            ink.rounded_rectangle(key, 2, "#40494d" if worn else "#30383e", "#535c61")
            legend(ink, font, (x+end)//2, y+7, label)
            finish.rounded_rectangle(key, 2, (255, 92 if worn else 154, 0))
            bump.rounded_rectangle(key, 2, 188, 144)
        assert unit == 19
    for x in (30, 392):
        for i in range(3):
            for y in range(43, 160, 4):
                point = x+i*3, y+2*(i % 2)
                ink.point(point, "#202b33")
                bump.point(point, 37)


def details(sheet):
    ink, finish, bump = map(ImageDraw.Draw, (sheet.rgb, sheet.orm, sheet.height))
    pad = (145, 175, 277, 245)
    ink.rounded_rectangle(pad, 5, "#586c78", "#283943", 2)
    finish.rounded_rectangle(pad, 5, (255, 104, 0), (188, 124, 95))
    bump.rounded_rectangle(pad, 5, 107, 47)
    ink.line((160, 244, 261, 244), "#adbbbd")
    # Rotate the sockets into the long, narrow strip wrapped down the side.
    ink.rectangle((420, 0, 459, 511), "#455763")
    finish.rectangle((420, 0, 459, 511), (255, 108, 168))
    for y in (152, 179, 218):
        slot = (427, y, 433, y+16)
        ink.rounded_rectangle(slot, 2, "#13181b", "#839093")
        ink.line((429, y+3, 429, y+13), "#425565")
        bump.rounded_rectangle(slot, 2, 25)
        finish.rounded_rectangle(slot, 2, (130, 176, 12))
    for v in range(305, 356, 4):
        ink.line((427, v, 433, v), "#16252c", 2)
        bump.line((427, v, 433, v), 27, 2)


def laptop_sheet():
    sheet = Sheet(464, 0, 2)
    aluminium(sheet)
    keycaps(sheet)
    details(sheet)
    return sheet
