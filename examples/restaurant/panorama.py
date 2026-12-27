"""Framed coastal triptych for the two former window bays above the banquettes."""

from math import cos

from PIL import Image, ImageDraw

from colour import (CEDAR, CHILLI, CORAL, CREAM, DENIM, GOLD, HONEY, INK, JADE, MINT, NAVY,
                    PEACH, SALT, SEA)
from prints import cutter


def coast():
    image = Image.new("RGB", (1152, 608), PEACH)
    d = ImageDraw.Draw(image)
    d.ellipse((111, 54, 382, 325), HONEY)
    d.polygon([(0, 266), (254, 228), (439, 281), (650, 191), (890, 245), (1152, 193),
               (1152, 474), (0, 474)], MINT)
    for i, x in enumerate(range(730, 1160, 84)):
        y = 206 + (i * 43) % 70
        d.rectangle((x, y, x + 81, 394), (CREAM, SEA, CHILLI)[i % 3])
        d.polygon([(x - 6, y), (x + 40, y - 59), (x + 87, y)], INK)
        for u in (x + 15, x + 49):
            for v in (y + 17, y + 61):
                d.rectangle((u, v, u + 16, v + 24), NAVY)
    d.polygon([(935, 299), (959, 70), (1018, 70), (1044, 299)], CREAM)
    for y in (95, 183):
        d.rectangle((957 - (y - 95) // 8, y, 1020 + (y - 95) // 8, y + 40), CHILLI)
    d.rectangle((946, 48, 1031, 84), INK)
    d.rectangle((965, 54, 1012, 76), HONEY)
    d.polygon([(934, 48), (989, 11), (1043, 48)], CHILLI)
    for i, tint in enumerate((JADE, SEA, NAVY, INK)):
        points = [(x, 319 + i * 81 + 21 * cos(0.013 * x + 2 * i)) for x in range(1153)]
        d.polygon(points + [(1152, 608), (0, 608)], tint)
    for x, y in ((392, 64), (448, 106), (299, 112), (685, 92)):
        d.line([(x - 29, y), (x, y + 14), (x + 26, y - 8)], fill=INK, width=6)
    cutter(d, 518, 365, 246, SALT, CHILLI)
    cutter(d, 155, 346, 103, CREAM, GOLD)
    return image


def harbour():
    image = Image.new("RGB", (1152, 608), NAVY)
    d = ImageDraw.Draw(image)
    d.ellipse((835, 48, 1054, 267), CREAM)
    d.ellipse((805, 18, 1002, 215), NAVY)
    for i in range(32):
        x, y = 31 + i * 139 % 1092, 13 + i * 113 % 201
        if 760 < x < 1070:
            continue
        d.line((x - 6, y, x + 6, y), HONEY, 3)
        d.line((x, y - 6, x, y + 6), HONEY, 3)
    for i in range(9):
        x, y = i * 112 - 37, 203 + i * 57 % 128
        d.rectangle((x, y, x + 107, 376), (DENIM, SEA, INK)[i % 3])
        d.polygon([(x - 3, y), (x + 53, y - 71), (x + 111, y)], INK)
        for u in (x + 16, x + 44, x + 72):
            d.rectangle((u, y + 19, u + 16, y + 51), HONEY)
    for i, tint in enumerate((INK, SEA, DENIM, INK)):
        points = [(x, 345 + i * 74 + 18 * cos(0.012 * x + 1.5 * i)) for x in range(1153)]
        d.polygon(points + [(1152, 608), (0, 608)], tint)
    for i in range(15):
        x, y = 947 + 28 * cos(i * 1.8), 345 + i * 16
        d.line((x - 77 + i * 3, y, x + 77 - i * 3, y), HONEY, 5)
    cutter(d, 631, 329, 216, CORAL, CREAM)
    cutter(d, 161, 392, 143, MINT, GOLD)
    return image


def panorama(m):
    """Turn the same triptych around for the evening view of the harbour."""
    m.box(CEDAR, (0, 0, 0.79), (2.86, 0.061, 1.58), 0.012)
    if m.near:
        m.box(GOLD, (0, 0, 0.79), (2.784, 0.076, 1.489))
        for side in (-1, 1):
            m.box(CREAM, (side * 1.3525, 0, 0.79), (0.045, 0.092, 1.454))
            m.box(CREAM, (0, 0, 0.79 + side * 0.7145), (2.66, 0.092, 0.025))
        m.panel(coast, (0, -0.046, 0.79), 2.66, 1.404)
        m.panel(harbour, (0, 0.046, 0.79), 2.66, 1.404, (0, 0, 180))
        if m.fine:
            for x in (-0.54, 0.54):
                m.box(CREAM, (x, 0, 0.79), (0.039, 0.106, 1.438))
                m.box(GOLD, (x, 0, 0.79), (0.015, 0.116, 1.427))
