"""One fixed wayfinding layer for the shell. All plaques share a single small texture atlas."""

from functools import lru_cache
from math import cos, pi, sin

from PIL import Image, ImageDraw, ImageFont

from examples.cladding import open_box
from examples.glow import sign
from finishes import ASH, CORAL, FOAM, INK, LIGHT, LIME, PETROL, SEA, SUN, WHITE

# (caption, X, depth, facing) in the same frame as the shell.
ROOMS = (
    ("BÜRO  BOOKING", -10, 5.1, 180),
    ("BÜRO  LEITUNG", -5.65, 5.1, 180),
    ("LOUNGE + MASKE", 5.82, 5.1, 180),
    ("REGIE", -6.55, 7.65, 0),
    ("VOCALBOOTH", -1.35, 11.2, 90),
    ("AUFNAHME", -1.35, 15.55, 90),
    ("MIXRAUM", 9.6, 7.65, 0),
    ("VIDEO", 1.35, 15.55, -90),
    ("LAGER", 5.85, 7.65, 0),
    ("WC  1", 1.35, 8.55, -90),
    ("WC  2", 1.35, 11.65, -90),
)


def text(draw, at, words, size, colour, weight=0):
    font = ImageFont.load_default(size=size)
    l, t, r, b = font.getbbox(words)
    draw.text((at[0]-(r+l)/2, at[1]-(t+b)/2), words, font=font, fill=colour, stroke_width=weight)


def sun(draw, x, y, radius):
    draw.ellipse((x-radius, y-radius, x+radius, y+radius), SUN)
    for i, colour in enumerate((CORAL, INK, SEA)):
        points = [(x+u, y+radius*(.07+.24*i+.142*sin(pi*u/radius))) for u in range(-radius, radius+1)]
        draw.line(points, colour, max(2, round(.154*radius)))


@lru_cache
def header():
    image = Image.new("RGB", (1024, 192), PETROL)
    draw = ImageDraw.Draw(image)
    sun(draw, 97, 96, 68)
    text(draw, (588, 74), "L I C H T F L U T", 104, WHITE, 2)
    text(draw, (588, 152), "T O N    +    F I L M      /      O S T S T R A N D", 29, SUN)
    return image


def fascia(m):
    m.framed(INK, (0, -.076, .601), (6.4, .152, 1.202), sign(header), (6.27, 1.1), .019)
    if m.near:
        m.box(ASH, (0, -.077, 1.227), (6.457, .17, .05))
        m.box(LIGHT, (0, -.09, .018), (6.32, .166, .022))
        if m.fine:
            for x in (-3.04, 3.04):
                m.box(INK, (x, .085, .615), (.106, .17, .837))


@lru_cache
def plaques():
    image = Image.new("RGB", (768, 384), PETROL)
    draw = ImageDraw.Draw(image)
    for i, (name, *_) in enumerate(ROOMS):
        x, y = 384*(i % 2), 64*(i//2)
        fill = (SUN if i < 3 else CORAL if i < 8 else FOAM)
        draw.rounded_rectangle((x+7, y+7, x+65, y+57), 6, fill=fill)
        text(draw, (x+36, y+32), f"{i+1:02d}", 32, INK, 1)
        text(draw, (x+221, y+32), name, min(39, 438//len(name)), WHITE, 1)
    return image


def signs(m):
    """Map each caption into its own frame aperture, even at grazing angles."""
    window = (1.724, .285)
    for i, (_, x, y, angle) in enumerate(ROOMS):
        dx, dy = round(sin(angle*pi/180)), -round(cos(angle*pi/180))
        turn = (0, 0, angle)

        def at(distance, z):
            return (x+dx*distance, y+dy*distance, z)

        m.put(INK, open_box((1.78, .06, .335), "+y", at=at(.18, 2.739), window=window, turn=turn))
        m.panel(plaques, at(.21, 2.739), *window, turn)
        panel = m.parts[-1][1]
        panel.uv0[:] = (panel.uv0 + [i % 2, i//2]) / [2, 6]
        if m.near:
            m.box(ASH, at(.19, 2.934), (1.79, .079, .055), .008, turn)


@lru_cache
def guide():
    """A floor directory seen from the reception desk, numbered to match the lintels."""
    image = Image.new("RGB", (384, 512), INK)
    draw = ImageDraw.Draw(image)
    sun(draw, 55, 54, 35)
    text(draw, (235, 55), "LICHTFLUT", 40, WHITE, 1)
    for i, (name, *_) in enumerate(ROOMS):
        y = 110+i*34
        text(draw, (53, y), f"{i+1:02d}", 21, SUN if i < 3 else CORAL if i < 8 else FOAM)
        draw.text((96, y-15), name, font=ImageFont.load_default(size=22), fill=LIME)
    draw.line((28, 476, 356, 476), SEA, 3)
    return image


def directory(m):
    m.framed(ASH, (0, -.033, .835), (1.254, .066, 1.67), guide, (1.192, 1.598), .012)
    if m.near:
        m.box(INK, (0, -.051, 1.696), (1.32, .102, .052))
    if m.fine:
        m.box(LIGHT, (0, -.086, 1.66), (1.214, .03, .019))
