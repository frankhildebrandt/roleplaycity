"""Seeded weathering, timber joints and hand-lettered boards for the five clearings."""

from functools import cache
from math import atan2, degrees, hypot

import numpy as np
from PIL import Image, ImageColor, ImageDraw

from examples.gaengeviertel.surfaces import grain, tile
from examples.inselleben.finishes import lettering
from examples.tontechnik.finishes import front

IRON, STEEL, ZINC, TAR = "#243034", "#536469", "#96A5A4", "#262424"
OAK, CEDAR, PINE, END = "#966039", "#673C27", "#D59D5B", "#F2C986"
CREAM, OXIDE, GOLD, TEAL = "#F5E7C3", "#9E422B", "#ECAF3B", "#205A54"


@cache
def planks(colour, upright=False, count=12):
    """Bake the saw kerfs, end checks and faded edges into one reusable swatch."""
    rng = np.random.default_rng(814)
    y, x = np.indices((192, 256))
    row = y*count//192
    crack = (y*count) % 192
    wave = y + .84*np.sin(.07*x + row) + 1.65*np.sin(.023*x+.4*y)
    shade = rng.normal(0, 9, count)[row] + 6*np.sin(wave*2.7)
    shade += grain(rng, x.shape, 16)*7 + rng.normal(0, 3, x.shape)
    shade[crack < count] -= 47
    shade[crack >= 192-count] += 17
    shade[(x % 239 == 9) & (abs(crack-94) < count)] -= 52
    rgb = np.asarray(ImageColor.getrgb(colour)) + shade[..., None]
    image = tile(rgb).convert("RGB")
    return image.transpose(Image.Transpose.ROTATE_90) if upright else image


@cache
def weather(colour, rust=False):
    """Irregular exposed patches, water streaks and a darker damp line at the base."""
    rng = np.random.default_rng(142 if rust else 651)
    size = 192, 256
    y, x = np.indices(size)
    dry = grain(rng, size, 32)
    fleck = grain(rng, size, 4)
    flow = grain(rng, (24, 256), 8).repeat(8, axis=0)
    damp = np.exp(-y/29) + .38*np.exp((y-192)/23)
    shade = dry*9 + fleck*5 + rng.normal(0, 4, size) - 25*damp - 8*flow
    patches = np.clip(dry+.26*fleck+.32*flow+1.6*damp-1.42, 0, 1)
    pigment = np.array(ImageColor.getrgb(colour))
    damage = [139, 66, 39] if rust else [111, 102, 80]
    return tile(pigment + shade[..., None] + patches[..., None]*(damage-pigment)).convert("RGB")


@cache
def printwork(title, subtitle, bg, ink, worn=False, style="sans"):
    board = Image.new("RGB", (640, 144), bg)
    d = ImageDraw.Draw(board)
    d.rounded_rectangle((7, 7, 632, 136), 12, outline=ink, width=3)
    for x in (20, 620):
        d.ellipse((x-3, 69, x+3, 75), ink)
    lettering(d, (320, 52 if subtitle else 72), title, 70, ink, 552, style)
    if subtitle:
        lettering(d, (320, 108), subtitle, 26, ink, 553)
    if worn:
        rng = np.random.default_rng(562)
        patina = weather(bg, True).resize(board.size)
        mask = Image.fromarray(rng.integers(10, 95, (144, 640), dtype="uint8"))
        board = Image.composite(patina, board, mask)
        d = ImageDraw.Draw(board)
        for _ in range(250):
            x, y = map(int, rng.integers((0, 0), board.size))
            d.line((x, y, x+int(rng.integers(1, 23)), y-1), "#624637")
    return board


def placard(m, at, size, artwork, trim=IRON):
    """Map only the printed face, preserving timber edges and a compact distant silhouette."""
    box = m.box(trim, at, size, .009)
    front(m, box, artwork)
    if m.near:
        x, y, z = at
        w, d, h = size
        for sign in (-1, 1):
            m.box(trim, (x, y, z+sign*h/2), (w+.025, d+.022, .027))
            if m.fine:
                m.disc(ZINC, (x+sign*w*.475, y-d/2-.006, z), .015, .016, "+y", 8)


def panel(m, colour, at, size):
    """A load-bearing upright or wall that the server and camera can both hit."""
    m.solid(f"wall_{len(m.boxes)}", at, size)
    m.box(colour, at, size)


def beam(m, colour, a, b, y, depth, width, overlap=0):
    """Fit a rectangular timber between two points in the XZ elevation."""
    x, z = a
    u, h = b
    m.box(colour, ((x+u)/2, y, (z+h)/2), (hypot(u-x, h-z)+overlap, depth, width),
          turn=(0, -degrees(atan2(h-z, u-x)), 0))
