"""Street enamel, matching nameplates and the tenants' notice board."""

from functools import cache
from math import cos, radians, sin

from PIL import Image, ImageDraw

from examples.cafe.schrift import font
from examples.cladding import open_box
from examples.glow import sign
from finishes import BRASS, INK, MILK, OAK, RUST, SAGE, SAND, SUN, TEAL, WHITE
from plan import BATH, BEDROOM, FLATS, HALL


def text(draw, at, words, size, colour, width, style="sans"):
    face = font(size, style)
    if face.getlength(words) > width:
        face = font(int(size * width / face.getlength(words)), style)
    l, t, r, b = face.getbbox(words)
    draw.text((at[0]-(r+l)/2, at[1]-(t+b)/2), words, font=face, fill=colour)


def gull(draw, x, y, radius):
    draw.ellipse((x-radius, y-radius, x+radius, y+radius), SUN)
    outline = [(-1.33, -.51), (-.58, -.35), (0, -.02), (.45, -.49), (1.3, -.81),
               (.53, -.23), (.21, .22), (.39, .29), (.12, .33), (-.14, .49),
               (-.46, .42), (-.15, .26), (-.63, -.14)]
    draw.polygon([(x+u*radius, y+v*radius) for u, v in outline], WHITE)
    for i, colour in enumerate((TEAL, MILK)):
        draw.arc((x-radius, y+radius*(.37+.2*i), x+radius, y+radius*(.68+.2*i)), 5, 175, colour, 5)


@cache
def title():
    image = Image.new("RGB", (1024, 192), TEAL)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((7, 7, 1016, 184), radius=15, outline=SAND, width=4)
    gull(draw, 127, 95, 73)
    text(draw, (611, 97), "M Ö W E N H O F", 108, WHITE, 742, "bold")
    return image


def fascia(m):
    m.framed(INK, (0, -.051, .398), (4.208, .102, .796), sign(title), (4.146, .747), .012)
    if m.near:
        m.box(BRASS, (0, -.054, .816), (4.238, .126, .04))
    if m.fine:
        for x in (-1.88, 1.88):
            m.box(TEAL, (x, .045, .405), (.119, .09, .737))


@cache
def captions():
    image = Image.new("RGB", (512, 1024), MILK)
    draw = ImageDraw.Draw(image)
    for i, home in enumerate(FLATS):
        y = 128*i
        draw.rectangle((0, y, 511, y+127), home.accent)
        draw.rounded_rectangle((12, y+12, 118, y+115), radius=8, fill=MILK)
        text(draw, (65, y+64), f"{home.number:02d}", 70, home.accent, 91)
        text(draw, (311, y+64), home.name, 66, WHITE, 351, "bold")
    for row, name in ((4, "Bad / WC"), (5, "Schlafen")):
        text(draw, (256, 64+128*row), name, 69, TEAL, 392)
    draw.rectangle((0, 768, 255, 1023), INK)
    draw.rounded_rectangle((7, 775, 248, 1016), radius=15, outline=MILK, width=6)
    text(draw, (128, 892), "28", 159, WHITE, 209, "bold")
    gull(draw, 384, 894, 83)
    return image


def plaque(m, row, x, y, z, angle, width):
    """Fit a single tile of the nameplate atlas into each brass frame."""
    turn = (0, 0, angle)
    dx, dy = round(sin(radians(angle))), -round(cos(radians(angle)))
    size = (width, width/4)
    m.put(BRASS, open_box((width+.047, .044, width/4+.047), "+y", at=(x, y, z), turn=turn, window=size))
    m.panel(captions, (x+.022*dx, y+.022*dy, z), *size, turn)
    uv = m.parts[-1][1].uv0
    uv[:, 1] = (uv[:, 1]+row)/8
    if m.near:
        m.box(INK, (x, y, z+width/8+.047), (width+.081, .053, .046), .005, turn)


def entry(m):
    """Enamel house number and four colour-coded bell buttons under the porch."""
    m.framed(INK, (1.526, -.024, 1.526), (.396, .048, .396), captions, (.368, .368), .009)
    uv = m.parts[-1][1].uv0
    uv[:] = uv*[.5, .25]+[0, .75]
    m.box(INK, (-1.526, -.033, 1.397), (.336, .066, .679), .009)
    if not m.near:
        return
    m.panel(captions, (-1.526, -.067, 1.61), .192, .192)
    uv = m.parts[-1][1].uv0
    uv[:] = uv*[.5, .25]+[.5, .75]
    for i, home in enumerate(FLATS):
        z = 1.454-i*.112
        m.panel(captions, (-1.572, -.069, z), .201, .051)
        uv = m.parts[-1][1].uv0
        uv[:, 1] = (uv[:, 1]+i)/8
        m.disc(BRASS, (-1.414, -.077, z), .034, .023, "+y", 12)
        if m.fine:
            m.disc(home.accent, (-1.414, -.091, z), .023, .009, "+y", 12)


def plates(m):
    entry(m)
    for home in FLATS:
        side = home.side
        plaque(m, home.number-1, side*(HALL-.172), home.door+1.374, 1.568, -90*side, 1.05)
        for row, x in ((4, BATH), (5, BEDROOM)):
            plaque(m, row, x*side, home.partition-.172, 2.71, 0, .802)


@cache
def notice():
    image = Image.new("RGB", (600, 720), MILK)
    draw = ImageDraw.Draw(image)
    draw.rectangle((0, 0, 600, 113), TEAL)
    gull(draw, 70, 53, 38)
    text(draw, (346, 55), "MÖWENHOF", 61, MILK, 398, "bold")
    text(draw, (300, 149), "Zwei Zimmer   /   Kaltmiete im Monat", 30, INK, 548)
    for i, (flat, size, rent) in enumerate(zip(FLATS, (53, 60, 78, 89), (465, 645, 940, 1380))):
        y = 226+i*95
        draw.rounded_rectangle((23, y-34, 96, y+34), 7, flat.accent)
        text(draw, (59, y), f"{i+1:02d}", 36, WHITE, 58)
        text(draw, (205, y), flat.name, 37, INK, 191, "bold")
        text(draw, (364, y), f"{size} m²", 30, TEAL, 98)
        text(draw, (505, y), f"{rent} €", 35, INK, 132)
        draw.line((23, y+46, 577, y+46), SAND, 3)
    text(draw, (300, 603), "01 + 02   Vorderhaus", 33, TEAL, 520)
    text(draw, (300, 660), "03 + 04   Gartenhaus über den Hof", 30, TEAL, 546)
    return image


def directory(m):
    m.framed(OAK, (0, -.038, .691), (1.15, .076, 1.382), notice, (1.056, 1.273), .014)
    if m.near:
        m.box(TEAL, (0, -.07, 1.409), (1.187, .14, .054))
    if m.fine:
        for x in (-.552, .552):
            for z in (.032, 1.351):
                m.disc(BRASS, (x, -.077, z), .012, .008, "+y", 8)


def post(m):
    m.box(INK, (0, -.079, .435), (1.162, .158, .87), .016)
    m.solid("kasten", (0, -.093, .435), (1.162, .186, .87))
    for i, home in enumerate(FLATS):
        x, z = (i%2-.5)*.564, .644-.418*(i//2)
        m.box(home.accent, (x, -.171, z), (.546, .026, .396), .008)
        m.box(INK, (x, -.19, z+.076), (.403, .012, .048))
        if m.near:
            m.box(BRASS, (x, -.199, z+.098), (.431, .028, .028))
            m.box(SAGE, (x-.067, -.191, z-.087), (.309, .014, .091))
            m.panel(captions, (x-.067, -.199, z-.087), .292, .073)
            uv = m.parts[-1][1].uv0
            uv[:, 1] = (uv[:, 1]+i)/8
        if m.fine:
            m.disc(BRASS, (x+.181, -.191, z-.077), .023, .017, "+y", 10)
            m.box(INK, (x+.181, -.201, z-.077), (.006, .004, .028))
    if m.fine:
        m.box(WHITE, (.282, -.223, .692), (.255, .011, .114), turn=(-22, 0, 0))
        m.box(RUST, (.374, -.242, .667), (.039, .01, .034), turn=(-22, 0, 0))
