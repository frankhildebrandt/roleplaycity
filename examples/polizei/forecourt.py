"""Small reusable pieces for the approaches to the three stations."""

from functools import lru_cache
from math import sin, tau
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from printshop import BLUE, GOLD, MINT, NAVY, SEA, mark


@lru_cache
def stonework():
    image = Image.new("RGB", (512, 512), "#998d7c")
    rng = Random(87)
    d = ImageDraw.Draw(image)
    for row in range(16):
        for column in range(8):
            x, y = 64*column, row*32
            colour = rng.choice(("#e2d4b8", "#d9cdb6", "#d4c6a9", "#ddceb4", "#ded3bd"))
            if row in (0, 15) or column in (0, 7):
                colour = rng.choice(("#c4bbab", "#cdc2ad", "#d6c9b0"))
            offset = 32 if row % 2 else 0
            for u in (x-offset, x-offset+512):
                d.rounded_rectangle((u+1, y+1, u+63, y+31), 2, colour)
                d.line((u+3, y+2, u+60, y+2), "#ede2ca")
                d.line((u+3, y+31, u+60, y+31), "#b0a594")
    return image


def pflaster(m):
    """Four-metre grid. Non-blocking, with the top 12 mm above flat ground."""
    m.box("putty", (0, 0, -.024), (4, 4, .061))
    if m.lod < 2:
        m.panel(stonework(), (0, 0, .012), 4, 4, (-90, 0, 0))
        if not m.lod:
            for y in (-1.985, 1.985):
                m.box("sand", (0, y, .009), (4, .023, .009))


@lru_cache
def banner():
    image = Image.new("RGB", (576, 384), BLUE)
    draw = ImageDraw.Draw(image)
    for i, fill in enumerate((NAVY, SEA, GOLD, MINT)):
        draw.polygon(((0, 209+i*45), (576, 130+i*57), (576, 384), (0, 384)), fill)
    mark(draw, 207, 183, 142)
    return image


def flagge(m):
    m.solid("mast", (0, 0, 2.45), (.257, .257, 4.9))
    m.disc("slate", (0, 0, .146), .201, .292)
    m.disc("silver", (0, 0, 2.57), .045, 4.78, sides=12)
    if m.lod < 2:
        m.oval("gold", (0, 0, 4.987), (.078, .078, .09))
    if not m.lod:
        m.disc("navy", (0, 0, .303), .115, .163)
        m.disc("gold", (0, 0, .367), .116, .025)
        m.disc("white", (.064, 0, 2.993), .007, 3.522, sides=6)
        for z in (3.712, 4.76, 1.286):
            m.disc("brass", (0, 0, z), .067, .055, sides=8)
    n = (12, 5, 1)[m.lod]
    points, uv, faces = [], [], []
    for i in range(n+1):
        t = i/n
        for top in (0, 1):
            points.append((.054+t*1.633, .146*t*sin(1.34*tau*t+top*.55), 3.693+top*1.09-.13*t))
            uv.append((t, 1-top))
        j = i*2
        if i < n:
            faces.extend(((j, j+2, j+1), (j+1, j+2, j+3)))
    for surface in (faces, [(a, c, b) for a, b, c in faces]):
        m.part(banner(), gw.mesh(points, surface, uv0=uv))
