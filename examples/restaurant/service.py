"""Reception, brass pass shelves and the sideboard facing the dining room."""

from PIL import Image, ImageDraw

from colour import (CEDAR, CHILLI, COCOA, CREAM, GOLD, HONEY, INK, NAVY, NUT, OAK,
                    SEA, TIN)
from prints import clover, greeting, text
from surfaces import oak


def pages():
    image = Image.new("RGB", (768, 480), CREAM)
    d = ImageDraw.Draw(image)
    for x, title in ((0, "Mittag"), (384, "Abend")):
        d.rectangle((x + 11, 12, x + 372, 468), outline=GOLD, width=3)
        text(d, (x + 192, 62), title, 46, CHILLI, "italic")
        for i in range(7):
            y = 126 + i * 49
            d.line((x + 34, y + 23, x + 343, y + 23), fill=GOLD, width=2)
            text(d, (x + 59, y), f"{i + 1:02}", 25, SEA, "sans")
            if i % 4 != 1:
                name = ("Hansen", "Jessen", "Möller", "Peters", "Brandt")[(i + x) % 5]
                text(d, (x + 188, y), name, 29, INK, "italic")
                clover(d, x + 324, y, 12, SEA)
    return image


def buch(m):
    m.box(CHILLI, (0, 0, 0.009), (0.482, 0.315, 0.018), 0.006)
    if not m.near:
        m.box(CREAM, (0, 0, 0.029), (0.456, 0.283, 0.032))
        return
    for side in (-1, 1):
        m.box(CREAM, (side * 0.114, 0, 0.032), (0.227, 0.284, 0.032), 0.006)
    m.panel(pages, (0, 0, 0.049), 0.443, 0.272, (-90, 0, 0))
    m.box(CEDAR, (0, 0.012, 0.049), (0.007, 0.315, 0.003))


def stift(m):
    """Loose enamel pen, lying flat with the nib towards the viewer."""
    if not m.near:
        m.panel(SEA, (0, 0, 0.009), 0.015, 0.18, (-90, 0, 0))
        return
    m.disc(SEA, (0, 0, 0.008), 0.008, 0.156, "+y", 12)
    m.disc(GOLD, (0, 0.064, 0.008), 0.0085, 0.012, "+y", 12)
    m.disc(GOLD, (0, -0.078, 0.008), 0.006, 0.021, "+y", 12)
    if m.fine:
        m.box(GOLD, (0, 0.046, 0.016), (0.005, 0.045, 0.003), 0.001)
        m.disc(INK, (0, -0.089, 0.008), 0.002, 0.008, "+y", 8)


def klingel(m):
    m.disc(COCOA, (0, 0, 0.019), 0.101, 0.038, sides=24)
    m.lathe(GOLD, (0, 0, 0), [(0.083, 0.042), (0.083, 0.059), (0.074, 0.089),
                               (0.054, 0.115), (0.023, 0.128)], sides=24)
    if m.near:
        m.disc(INK, (0, 0, 0.131), 0.01, 0.043, sides=10)
        m.disc(HONEY, (0, 0, 0.158), 0.029, 0.015, sides=16)
        if m.fine:
            m.disc(HONEY, (0, 0, 0.051), 0.087, 0.01, sides=24)


def empfang(m):
    m.box(INK, (0, 0, 0.078), (1.281, 0.563, 0.156))
    m.box(NAVY, (0, 0, 0.556), (1.339, 0.616, 0.912), 0.021)
    m.box(OAK, (0, 0, 1.046), (1.475, 0.726, 0.088), 0.02)
    if m.near:
        m.panel(oak, (0, 0, 1.091), 1.431, 0.682, (-90, 0, 0))
        for x in (-0.591, 0.591):
            m.box(SEA, (x, -0.326, 0.542), (0.088, 0.063, 0.807), 0.013)
        for z in (0.146, 0.948):
            m.box(GOLD, (0, 0, z), (1.351, 0.669, 0.027))
        m.box(GOLD, (0, -0.346, 0.644), (1.013, 0.049, 0.313), 0.014)
        m.panel(greeting, (0, -0.373, 0.644), 0.98, 0.28)
        if m.fine:
            for i in range(-8, 9):
                m.box(INK, (i * 0.06, -0.312, 0.312), (0.017, 0.023, 0.277))
            for z in (0.36, 0.76):
                m.box(CEDAR, (0, 0.318, z), (1.167, 0.036, 0.347), 0.01)
                m.box(GOLD, (0, 0.358, z + 0.076), (0.373, 0.048, 0.031), 0.009)
    m.solid("host", (0, 0, 0.545), (1.435, 0.685, 1.09))


def passmodul(m):
    m.box(INK, (0, 0, 0.085), (1.991, 0.683, 0.17))
    m.box(SEA, (0, 0, 0.56), (1.998, 0.746, 0.864))
    m.box(CREAM, (0, 0, 1.039), (2, 0.912, 0.082), 0.014)
    if m.near:
        m.box(NAVY, (0, -0.38, 0.56), (1.873, 0.066, 0.709))
        m.box(SEA, (0, -0.42, 0.56), (1.763, 0.031, 0.609))
        for z in (0.17, 0.951):
            m.box(GOLD, (0, -0.011, z), (1.996, 0.796, 0.031))
        for x in (-0.477, 0.477):
            m.box(TIN, (x, 0.38, 0.573), (0.928, 0.03, 0.719), 0.011)
            m.box(INK, (x, 0.398, 0.795), (0.333, 0.038, 0.054))
        if m.fine:
            for i in range(-9, 10):
                m.box(NAVY, (i * 0.088, -0.435, 0.56), (0.023, 0.01, 0.52))
            m.disc(GOLD, (0, -0.492, 0.209), 0.025, 2, "+x", 12)
            for x in (-0.77, 0.77):
                m.disc(GOLD, (x, -0.439, 0.209), 0.021, 0.133, "+y", 8)
    m.solid("pass", (0, -0.017, 0.54), (2, 0.899, 1.08))


def bruecke(m):
    m.box(INK, (0, 0, 1.117), (2, 0.528, 0.094), 0.018)
    for side in (-1, 1):
        x = 0.937 * side
        m.disc(GOLD, (x, 0, 0.538), 0.036, 1.076, sides=14)
        if m.near:
            for h in (0.045, 1.036):
                m.disc(INK, (x, 0, h), 0.059, 0.091, sides=16)
    if m.near:
        m.box(GOLD, (0, -0.269, 1.11), (1.998, 0.01, 0.03))
        if m.fine:
            for x in (-0.823, 0.823):
                m.box(GOLD, (x, 0, 1.189), (0.014, 0.445, 0.065), 0.006)
    m.solid("shelf", (0, 0, 1.117), (2, 0.528, 0.094))


def anrichte(m):
    m.box(INK, (0, 0, 0.077), (1.95, 0.575, 0.154))
    m.box(NAVY, (0, 0, 0.544), (2.024, 0.67, 0.824), 0.024)
    m.box(CEDAR, (0, 0, 0.97), (2.132, 0.759, 0.094), 0.024)
    m.box(NUT, (0, 0.214, 1.84), (2.024, 0.121, 1.74))
    m.box(OAK, (0, 0.011, 2.719), (2.152, 0.598, 0.082), 0.017)
    if m.near:
        for x in (-0.976, 0.976):
            m.box(NAVY, (x, 0.032, 1.85), (0.09, 0.529, 1.7), 0.017)
        for x in (-0.493, 0.493):
            m.box(SEA, (x, -0.354, 0.549), (0.922, 0.078, 0.689), 0.02)
            m.box(NAVY, (x, -0.398, 0.549), (0.805, 0.027, 0.576), 0.009)
            m.disc(GOLD, (x * 0.359, -0.435, 0.662), 0.034, 0.064, "+y", 12)
        for h in (1.564, 2.126):
            m.box(OAK, (0, -0.046, h), (1.898, 0.466, 0.064), 0.011)
            if m.fine:
                m.disc(GOLD, (0, -0.207, h + 0.117), 0.014, 1.934, "+x", 10)
                for x in (-0.893, 0, 0.893):
                    m.disc(GOLD, (x, -0.207, h + 0.068), 0.014, 0.138, sides=8)
        m.panel(oak, (0, 0, 1.018), 2.074, 0.692, (-90, 0, 0))
    m.solid("hutch", (0, 0, 1.38), (2.08, 0.73, 2.76))
