"""Freestanding pedal bin and wall-mounted handover schedule."""

from functools import lru_cache

from PIL import Image, ImageDraw

from stoffe import spun
from grafik import CREAM, GOLD, INK, SEA, text, wings


@lru_cache
def appointments():
    face = Image.new("RGB", (1024, 512), CREAM)
    d = ImageDraw.Draw(face)
    d.rectangle((0, 0, 1024, 87), INK)
    text(d, 512, 41, "ÜBERGABEPLAN", 60)
    for s in (-1, 1):
        wings(d, 512+268*s, 40, 143, s)
    for i, day in enumerate(("MO", "DI", "MI", "DO", "FR", "SA")):
        x = 106+i*150
        d.rectangle((x, 97, x+147, 156), SEA)
        text(d, x+74, 126, day, 39)
        d.line((x, 157, x, 496), "#9cb9b3", width=3)
    for i, hour in enumerate((8, 10, 12, 14, 16)):
        y = 157 + 68*i
        text(d, 52, y+34, f"{hour:02d}", 36, INK)
        d.line((20, y, 1005, y), "#9cb9b3", width=3)
    for col, row, name in ((0, 2, "Koralle"), (1, 0, "Sanddorn"), (2, 1, "Nebel"), (2, 4, "Petrol"),
                           (3, 3, "Bernstein"), (4, 0, "Gischt"), (4, 3, "Lagune"), (5, 1, "Muschel")):
        x, y = 181+150*col, 191+68*row
        colour = (GOLD, "#78d6c5", "#fe9260")[(col+row) % 3]
        d.rounded_rectangle((x-65, y-24, x+65, y+24), radius=7, fill=colour)
        text(d, x, y, name, 27, INK, width=121)
    return face


def uebergabeplan(m):
    m.images["termine"] = appointments()
    m.box("petrol", (0, -.035, .566), (2.135, .07, 1.132), .032)
    m.panel("termine", (0, -.088, .582), 2.032, 1.016)
    if m.lod == 2:
        return
    m.box("ash", (0, -.083, .041), (2.046, .146, .057), .008)
    if not m.lod:
        for i, cap in enumerate(("coral", "lagoon", "navy")):
            x = .22+i*.187
            m.disc("white", (x, -.116, .086), .015, .139, "+x", 10)
            m.disc(cap, (x+.076, -.116, .086), .016, .038, "+x", 10)
        m.box("slate", (-.69, -.111, .099), (.165, .065, .058), .014)


def treteimer(m):
    sides = 32 if not m.lod else 20
    if not m.lod:
        m.images["satin"] = spun()
        m.lathe("petrol", (0, 0, .38), [(.161, 0), (.161, .027), (.157, .036), (.145, .042)], sides=sides)
    else:
        m.disc("petrol", (0, 0, .401), .161, .042)
    m.disc("navy", (0, 0, .029), .156, .058, sides=sides)
    m.disc("ice" if m.lod else "satin", (0, 0, .212), .149, .348, sides=sides)
    if m.lod == 2:
        return
    m.disc("silver", (0, 0, .371), .155, .023, sides=sides)
    m.box("steel", (0, -.162, .033), (.123, .117, .026), .01)
    m.box("navy", (0, .147, .39), (.102, .067, .055), .013)
    if not m.lod:
        m.disc("turquoise", (0, 0, .422), .144, .012, sides=sides)
        m.disc("steel", (0, .159, .389), .012, .12, "+x", 12)
        for i in range(-2, 3):
            m.box("navy", (i*.021, -.19, .047), (.01, .046, .004))
        m.box("petrol", (0, -.149, .267), (.085, .021, .051), .008)
        m.box("white", (0, -.162, .267), (.054, .007, .01))
