"""Projector, screen and party speaker."""

from functools import cache, partial
from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from examples.glow import Glow, screen
from examples.kneipe.brand import text

from colours import ALU, CHARCOAL, EMBER, PALE, PINK, SOOT, WHITE
from prints import fixtures, match, rings, sunset


def canvas(m, picture=match):
    """A pull-down screen, 2.3 metres wide. The origin lies below its case at floor level."""
    m.box(PALE, (0, -.06, 2.3), (2.42, .09, .09), .018)
    m.box(SOOT, (0, -.05, 1.52), (2.24, .008, 1.5))
    m.panel(screen(picture), (0, -.056, 1.555), 2.16, 1.215)
    m.box(WHITE, (0, -.05, .76), (2.28, .024, .026), .006)
    if m.fine:
        m.rail(SOOT, [(0, -.05, .75), (0, -.05, .7)], .004, sides=6)


def projector(m):
    """It hangs from its origin at the beam and looks towards -Y."""
    m.box(SOOT, (0, 0, -.01), (.12, .12, .02), .004)
    m.disc(SOOT, (0, 0, -.09), .016, .16, sides=10)
    m.box(PALE, (0, 0, -.22), (.34, .27, .12), .02)
    m.disc(CHARCOAL, (.09, -.145, -.215), .043, .03, "+y", 20)
    m.disc(Glow("#DDF0FF", 4), (.09, -.161, -.215), .026, .004, "+y", 16)
    if m.near:
        for i in range(6):
            m.box(SOOT, (-.02-.022*i, -.1355, -.22), (.01, .003, .07))
        for side in (-1, 1):
            m.box(CHARCOAL, (side*.1705, .01, -.22), (.003, .17, .05))
    if m.fine:
        m.rail(SOOT, [(-.1, .13, -.2), (-.14, .2, -.14), (-.1, .16, -.02), (-.02, .05, 0)], .004, .03, 6)


def ring(m, paint, z, inner, outer, y):
    """A flat band of light that carries its own gradient around the woofer."""
    n = m.sides(40)
    points, uv, faces = [], [], []
    for i in range(n+1):
        a = tau*i/n
        for r, v in ((inner, 1), (outer, 0)):
            points.append((r*sin(a), y, z+r*cos(a)))
            uv.append((i/n*.98+.01, v))
    for i in range(n):
        a = 2*i
        faces.extend(((a, a+3, a+1), (a, a+2, a+3)))
    m.put(paint, gw.mesh(points, faces, uv0=uv, two_sided=True))


def speaker(m):
    """Two woofers share a figure of eight in pink and orange light. Wheels and a handle stand at the back."""
    m.box(SOOT, (0, .01, .41), (.37, .33, .78), .045)
    m.box(CHARCOAL, (0, -.155, .41), (.32, .02, .7), .009)
    glow = Glow(rings, 3)
    for z in (.255, .535):
        ring(m, glow, z, .094, .125, -.168)
        m.lathe("#1D1F22", (0, -.166, z), [(0, -.012), (.093, -.012), (.093, .004), (.085, -.004), (.03, .014), (0, .014)], 32, (90, 0, 0))
        m.disc(CHARCOAL, (0, -.184, z), .032, .012, "+y", 20)
    if m.near:
        m.box(PINK, (0, -.169, .745), (.24, .006, .009))
        m.box(EMBER, (0, -.169, .072), (.24, .006, .009))
        for side in (-1, 1):
            m.disc(SOOT, (side*.16, .15, .05), .05, .05, "+x", 18)
            m.rail(CHARCOAL, [(side*.12, .18, .7), (side*.12, .19, .86)], .01, sides=8)
        m.rail(CHARCOAL, [(-.12, .19, .86), (.12, .19, .86)], .014, sides=10)
    if m.fine:
        m.panel(badge, (0, -.1665, .395), .13, .026)
    m.solid("speaker", (0, .01, .41), (.38, .36, .82))


@cache
def badge():
    """Fordham of Klint also builds radios and telephones."""
    image = Image.new("RGB", (192, 40), "#17191B")
    text(ImageDraw.Draw(image), 96, 21, "FORDHAM", 30, "#D5C8AE", "sans")
    return image


def schedule(m, artwork=fixtures):
    """The fixture list on thin card, 1.3 metres wide. Its origin is the middle of the back."""
    m.framed(SOOT, (0, -.005, 0), (1.32, .01, .8), artwork, (1.3, .78))


cinema = partial(canvas, picture=sunset)
