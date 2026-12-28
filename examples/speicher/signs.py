"""One type system for the loading bay, wayfinding, framed records and session sheet."""

from functools import lru_cache
from math import cos, radians, sin

import greenware as gw
from PIL import Image, ImageDraw, ImageFont

from examples.cladding import open_box
from examples.glow import sign
from finishes import BRASS, GOLD, INK, IRON, IVORY, JADE, MIST, NUT, OAK, PAPER, RED, TIDE, WINE
from plan import LOUNGE, PORTALS, Portal, SKIN


def text(draw, x, y, words, size, colour, weight=0):
    """Use only the portable font embedded in Pillow."""
    font = ImageFont.load_default(size=size)
    left, top, right, bottom = font.getbbox(words)
    center = x-(left+right)/2, y-(top+bottom)/2
    draw.text(center, words, font=font, fill=colour, stroke_width=weight)


def mark(d, x, y, k):
    """A slotted brass microphone over two wake lines."""
    def box(a, b, w, h):
        return x+k*a, y+k*b, x+k*(a+w), y+k*(b+h)

    d.ellipse(box(-99, -99, 198, 198), fill=TIDE, outline=GOLD, width=round(4*k))
    d.rounded_rectangle(box(-26, -76, 52, 94), 26*k, fill=IVORY)
    for i in range(5):
        d.line(box(-23, -52+i*12, 46, 0), TIDE, width=round(5*k))
    d.arc(box(-40, -48, 80, 80), 0, 180, GOLD, width=round(7*k))
    d.line(box(0, 29, 0, 28), GOLD, width=round(7*k))
    for j in (0, 13):
        d.line([(x+t*k, y+k*(j+54+5*sin(t*.097))) for t in range(-52, 53)], IVORY, width=round(4*k))


@lru_cache
def logo():
    image = Image.new("RGB", (1024, 192), INK)
    d = ImageDraw.Draw(image)
    mark(d, 99, 96, .88)
    text(d, 605, 72, "S P E I C H E R   7", 91, IVORY, 2)
    text(d, 605, 151, "TONSTUDIO    /    FILM    /    WESTHAFEN", 30, GOLD, 1)
    for x in (216, 963):
        for i, h in enumerate((13, 30, 55, 37, 20)):
            d.line((x+i*8, 73-h, x+i*8, 73+h), JADE, 4)
    return image


def fascia(m):
    m.framed(BRASS, (0, -.096, .555), (5.82, .192, 1.11), sign(logo), (5.63, 1.055), .012)
    if m.near:
        for z in (.027, 1.083):
            m.box(IRON, (0, -.117, z), (5.95, .25, .066))
        if m.fine:
            for x in (-2.861, 2.861):
                for z in (.13, .98):
                    m.disc(GOLD, (x, -.202, z), .025, .02, "+y", 10)


ROOMS = PORTALS + (Portal("EMPFANG", 3.55, 3.05, 0), Portal("LOUNGE", 0, LOUNGE, 0))


@lru_cache
def atlas():
    image = Image.new("RGB", (896, 624), INK)
    d = ImageDraw.Draw(image)
    for i, room in enumerate(ROOMS):
        x, y = 448*(i % 2), 104*(i//2)
        colour = JADE if i < 4 else RED if i in (4, 5, 6, 8, 9) else BRASS
        d.rectangle((x+10, y+10, x+86, y+93), fill=colour)
        text(d, x+48, y+52, f"{i+1:02d}", 43, IVORY, 1)
        text(d, x+263, y+52, room.label, 43 if len(room.label) < 9 else 39, PAPER, 1)
    return image


def signs(m):
    """Use a single atlas for all headers, independent of the moving doors."""
    for i, room in enumerate(ROOMS):
        angle = radians(room.face)
        nx, ny = sin(angle), -cos(angle)
        depth = .04 if i >= 10 else SKIN+.043
        x, y, z = room.x+nx*depth, room.depth+ny*depth, 2.895
        turn = (0, 0, room.face)
        m.put(BRASS, open_box((2.064, .084, .49), at=(x, y, z), turn=turn, window=(2, .44)))
        uv = [((i % 2+u)/2, (i//2+v)/6) for u, v in ((.01, .96), (.99, .96), (.99, .04), (.01, .04))]
        points = [(a, -.042, b) for a, b in ((-1, -.22), (1, -.22), (1, .22), (-1, .22))]
        m.put(atlas, gw.mesh(points, [(0, 1, 2), (0, 2, 3)], uv0=uv, at=(x, y, z), turn=turn))
        if i >= 10:
            for s in (-.81, .81):
                m.box(INK, (x+s, y, 3.62), (.031, .031, .96))
        if m.near:
            m.box(IRON, (x, y, z+.251), (2.12, .114, .032), turn=turn)
            if m.fine:
                m.box(GOLD, (x+nx*.063, y+ny*.063, z+.223), (1.93, .018, .013), turn=turn)


@lru_cache
def records():
    image = Image.new("RGB", (768, 320), INK)
    d = ImageDraw.Draw(image)
    for i, name in enumerate(("FLUTLICHT", "WELLENBRECHER", "BUGWELLE")):
        x = i*256+128
        tone = (GOLD, MIST, GOLD)[i]
        d.rectangle((x-118, 8, x+118, 312), fill=(TIDE, WINE, TIDE)[i], outline=tone, width=3)
        for r in range(102, 34, -1):
            d.ellipse((x-r, 128-r, x+r, 128+r), fill=BRASS if r % 6 == 0 else tone)
        for a in (15, 195):
            for r in range(35, 101):
                d.arc((x-r, 128-r, x+r, 128+r), a, a+24, IVORY if r % 4 else tone, width=2)
        d.ellipse((x-34, 94, x+34, 162), INK)
        mark(d, x, 128, .28)
        d.rectangle((x-94, 245, x+94, 294), fill=PAPER)
        text(d, x, 260, name, 15, INK, 1)
        text(d, x, 281, f"S7  /  00{i+1}     WESTHAFEN", 11, TIDE)
    return image


def awards(m):
    m.framed(NUT, (0, -.033, .544), (2.49, .066, 1.088), records, (2.39, .996), .009)
    if m.near:
        for x in (-.399, .399):
            m.box(BRASS, (x, -.072, .544), (.028, .012, 1.005))
        if m.fine:
            m.box(IRON, (0, -.058, 1.096), (2.56, .116, .03))
            m.box(GOLD, (0, -.124, 1.082), (2.19, .016, .025))


@lru_cache
def schedule():
    image = Image.new("RGB", (384, 320), PAPER)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 384, 65), fill=TIDE)
    text(d, 192, 33, "HEUTE IM SPEICHER", 26, IVORY, 1)
    for i, (hour, title) in enumerate((("10", "Schlagzeug aufbauen"), ("12", "Hafenchor / Probe"),
                                       ("15", "Stimmen / Take 4"), ("18", "Lichttest / Video"))):
        y = 94+i*52
        text(d, 52, y, hour+".00", 21, TIDE, 1)
        text(d, 225, y, title, 21, INK)
        d.line((14, y+24, 370, y+24), BRASS, 2)
    text(d, 192, 299, "Schlüssel am Empfang abgeben", 16, WINE)
    return image


def board(m):
    m.framed(IRON, (0, -.03, .666), (1.587, .06, 1.332), schedule, (1.512, 1.26), .009)
    if m.near:
        m.box(OAK, (0, -.076, .022), (1.618, .132, .052))
        if m.fine:
            for x, colour in ((-.36, RED), (-.14, INK)):
                m.disc(colour, (x, -.095, .061), .013, .174, "+x", 10)
