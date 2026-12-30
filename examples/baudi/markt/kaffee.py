"""The bakery's twin-group espresso machine, drip tray and porcelain cups."""

from functools import cache
from math import cos, sin, tau

from printshop import BLACK, DARK, DEEP, GOLD, MINT, PAPER, PETROL, SILVER, STEEL, WHITE, canvas, label


def fascia(m, paint, at, size, radius):
    """Round the four corners of the extruded control housing in the front plane."""
    if m.lod:
        m.box(paint, at, size)
        return
    w, h, depth = size
    outline = []
    for corner, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(5):
            angle = (corner + i/4)*tau/4
            outline.append((sx*(w/2-radius)+radius*cos(angle), sy*(h/2-radius)+radius*sin(angle)))
    with m.frame(at):
        front = [(x, y, depth/2) for x, y in outline]
        back = [(x, y, -depth/2) for x, y in outline]
        m.face(paint, front)
        m.face(paint, back[::-1])
        for i in range(len(outline)):
            m.face(paint, (back[i-1], back[i], front[i], front[i-1]))


def dial():
    image, d = canvas(96, 96, PAPER)
    for i in range(-6, 7):
        a = i*tau/18
        d.line((48+32*sin(a), 48-32*cos(a), 48+41*sin(a), 48-41*cos(a)), DARK if i < 4 else PETROL, 3)
    d.line((48, 48, 63, 23), BLACK, 4)
    d.circle((48, 48), 6, GOLD)
    return image


def group(m, x):
    sides = 26 if not m.lod else 14
    m.disc(DARK, (x, .358, .061), .071, .052, sides)
    m.disc(SILVER, (x, .322, .061), .064, .032, sides)
    m.disc(STEEL, (x, .294, .061), .029, .028, 16 if not m.lod else 10)
    m.bar(BLACK, (x, .323, .112), (x + .027, .323, .281), .017, 14 if not m.lod else 8)
    if m.lod == 0:
        m.disc(WHITE, (x, .114, .08), .092, .019, 28)
        m.profile(PAPER, (x, .121, .08), ((0, .038), (.014, .051), (.044, .062), (.101, .066)), 24, top=crema())
        m.rail(PAPER, [(x + .056, .196, .08), (x + .088, .197, .08), (x + .098, .181, .08),
                       (x + .089, .162, .08), (x + .052, .148, .08)], .009, 10)
        for i in range(-2, 3):
            m.bar(MINT if i == 2 else BLACK, (x + i * .039, .469, .239),
                  (x + i * .039, .469, .263), .012)
    for h in (.424, .518):
        m.box(DARK, (x, h, .247), (.199, .007, .01))


@cache
def crema():
    image, d = canvas(80, 80, WHITE)
    d.circle((40, 40), 36, "#d18b46")
    d.circle((40, 40), 31, "#984c23")
    for r in (8, 15, 23):
        d.arc((40-r, 40-r, 40+r, 40+r), 15, 292, PAPER, 3)
    return image


def siebtraeger(m):
    m.box(DEEP, (0, .058, 0), (.869, .074, .532))
    for x in (-.367, .367):
        for z in (-.182, .182):
            m.disc(DARK, (x, .017, z), .041, .034, 8)
    m.box(DARK, (0, .233, -.137), (.843, .291, .234), front=STEEL)
    fascia(m, PETROL, (0, .47825, -.011), (.913, .1555, .519), .034)
    fascia(m, GOLD, (0, .381, -.007), (.925, .039, .527), .012)
    fascia(m, STEEL, (0, .569, 0), (.903, .026, .503), .009)
    m.box(SILVER, (0, .098, .111), (.802, .013, .293))
    if m.lod == 2:
        return
    m.panel(label("K & K", DEEP, PAPER, (96, 48)), (0, .469, .252), .162, .086)
    if not m.lod:
        with m.frame((0, .193, -.018), pitch=90):
            m.disc(GOLD, (0, 0, 0), .059, .019, 32)
            m.disc(DARK, (0, .012, 0), .051, .009, 28, top=dial())
    for s in (-1, 1):
        group(m, s * .204)
        m.bar(DARK, (s * .382, .469, .226), (s * .382, .469, .292), .046, 24 if not m.lod else 12)
        m.bar(GOLD, (s * .382, .469, .291), (s * .382, .469, .298), .027, 20 if not m.lod else 12)
        m.rail(SILVER, [(s * .346, .395, .132), (s * .397, .304, .094), (s * .408, .159, .161)], .013)
        m.bar(GOLD, (s * .376, .584, .155), (s * .376, .656, .155), .011)
    m.bar(GOLD, (-.387, .657, .155), (.387, .657, .155), .012, 8)
    if not m.lod:
        for i in range(19):
            m.box(DARK, ((i - 9) * .039, .105, .121), (.012, .002, .227))
        for i in range(4):
            x = (i - 1.5) * .183
            m.profile(WHITE, (x, .582, -.012), ((0, .067), (.08, .062), (.11, .047)), 20)
            m.rail(PAPER, [(x + .058, .601, -.012), (x + .092, .611, -.012),
                           (x + .091, .643, -.012), (x + .055, .658, -.012)], .009)
