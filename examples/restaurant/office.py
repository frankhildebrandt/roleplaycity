"""Reservations and rota for Kutter & Klee. Static props on desk and wall."""

from PIL import Image, ImageDraw

from colour import (CEDAR, CHILLI, CORAL, CREAM, GOLD, HONEY, INK, JADE, MINT, NAVY,
                    NUT, SALT, SAND, SEA, SLATE, STEEL, SURF, TIN)
from prints import clover, cutter, text


def seating():
    image = Image.new("RGB", (640, 384), SALT)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 639, 68), INK)
    clover(d, 37, 34, 21, MINT)
    text(d, (78, 35), "Tischplan", 42, CREAM, anchor="lm")
    text(d, (609, 35), "Abend", 28, HONEY, "sans", "rm")
    for i, count in enumerate((4, 2, 4, 4, 2, 2)):
        x, y = 110 + i % 3 * 210, 149 + i // 3 * 138
        colour = SEA if i in (0, 3, 5) else CHILLI
        for j in range(count):
            u = x + (j // 2 * 2 - 1) * 32 if count == 4 else x
            v = y + (j % 2 * 2 - 1) * 47
            d.rounded_rectangle((u - 19, v - 9, u + 19, v + 9), 6, colour)
        w = 67 if count == 4 else 34
        d.rounded_rectangle((x - w, y - 33, x + w, y + 33), 34 if count == 2 else 11, colour)
        text(d, (x, y + 1), str(i + 1), 37, SALT, "sans")
    return image


def keys():
    image = Image.new("RGB", (512, 189), STEEL)
    d = ImageDraw.Draw(image)
    for row in range(5):
        for col in range(14):
            if row == 4 and 3 < col < 10:
                continue
            x, y = 2 + col * 36, 2 + row * 37
            w = 248 if row == 4 and col == 3 else 32
            d.rounded_rectangle((x, y, x + w, y + 31), 4, INK)
            if row < 4:
                d.line((x + 7, y + 8, x + 14, y + 8), TIN, 3)
    return image


def notebook(m):
    m.box(STEEL, (0, 0, 0.012), (0.413, 0.291, 0.024), 0.008)
    m.box(INK, (0, 0.17, 0.144), (0.413, 0.019, 0.263), 0.007, (-14, 0, 0))
    if m.near:
        m.panel(seating, (0, 0.1586, 0.147), 0.384, 0.23, (-14, 0, 0))
        m.box(TIN, (0, -0.088, 0.024), (0.144, 0.078, 0.002))
        if m.fine:
            m.panel(keys, (0, 0.04, 0.025), 0.378, 0.134, (-90, 0, 0))
            m.disc(SLATE, (0, 0.134, 0.023), 0.012, 0.38, "+x", 12)
            m.disc(JADE, (0.176, -0.146, 0.012), 0.003, 0.004, "+y", 8)


def roster():
    image = Image.new("RGB", (1024, 576), SAND)
    d = ImageDraw.Draw(image)
    d.rectangle((26, 19, 686, 546), SALT)
    d.rectangle((26, 19, 686, 113), INK)
    clover(d, 84, 66, 31, MINT)
    text(d, (350, 71), "Dienstplan", 58, CREAM)
    for i, day in enumerate(("Mo", "Di", "Mi", "Do", "Fr", "Sa", "So")):
        x = i * 90 + 86
        text(d, (x, 164), day, 34, SEA, "sans")
        for j in range(4):
            y = j * 79 + 205
            tint = (MINT, HONEY, CORAL, SURF, SALT)[(i + j * 3) % 5]
            d.rounded_rectangle((x - 37, y, x + 37, y + 64), 7, tint)
            if tint != SALT:
                d.line((x - 18, y + 32, x + 18, y + 32), INK, 5)
    d.rectangle((717, 21, 989, 253), MINT)
    cutter(d, 854, 149, 109, NAVY, CHILLI)
    d.rectangle((742, 301, 977, 527), HONEY)
    text(d, (858, 379), "Fischmarkt", 38, INK, "italic", width=204)
    text(d, (858, 452), "7 Uhr", 54, CHILLI)
    return image


def dienstplan(m):
    m.box(NUT, (0, -0.027, 0.45), (1.52, 0.054, 0.9), 0.014)
    if m.near:
        m.box(CEDAR, (0, -0.051, 0.45), (1.473, 0.027, 0.847))
        m.panel(roster, (0, -0.066, 0.45), 1.431, 0.805)
        if m.fine:
            for x, z in ((-0.64, 0.8), (0.182, 0.8), (0.48, 0.803), (0.484, 0.398)):
                m.disc(CHILLI, (x, -0.079, z), 0.016, 0.029, "+y", 12)
                m.disc(GOLD, (x, -0.095, z), 0.007, 0.006, "+y", 8)
