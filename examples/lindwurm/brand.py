"""The sign of the Lindwurm pharmacy: a wingless dragon coiled around a mortar."""

from functools import cache
from math import cos, pi, sin

from PIL import Image, ImageDraw, ImageFont

from examples.glow import sign
from materials import AMBER, BARK, BRASS, CELADON, CREAM, FOREST, IRON, MOSS, RUST, UMBER


@cache
def font(size, italic=False):
    names = ("Georgia Bold Italic.ttf", "DejaVuSerif-BoldItalic.ttf") if italic else (
        "Georgia Bold.ttf", "DejaVuSerif-Bold.ttf")
    for name in names:
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(draw, x, y, label, size, colour, italic=False):
    face = font(size, italic)
    l, t, r, b = face.getbbox(label)
    draw.text((x-(r+l)/2, y-(t+b)/2), label, font=face, fill=colour)


def dragon(d, cx, cy, r, body=CELADON, edge=FOREST, bowl=CREAM):
    """Draw the far half of each coil first, then the mortar, then the near half."""
    def at(x, y):
        return cx+x*r, cy+y*r

    def dot(x, y, size, fill):
        px, py = at(x, y)
        d.ellipse((px-size*r, py-size*r, px+size*r, py+size*r), fill)

    def coil(near):
        steps = 420
        for paint, grow in ((edge, .030), (body, 0)):
            for i in range(steps+1):
                t = i/steps
                a = -.35*pi + t*4.35*pi
                if (sin(a) > 0) != near:
                    continue
                dot(.575*cos(a)*(1-.16*t), .60-.98*t+.115*sin(a), .030+.072*min(1, 1.9*t)+grow, paint)

    def quad(points, fill):
        d.polygon([at(x, y) for x, y in points], fill)

    quad([(.30, -.62), (.40, -.66), (.16, -.06), (.05, -.06)], BRASS)
    dot(.36, -.66, .085, BRASS)
    coil(False)
    quad([(-.46, -.24), (.46, -.24), (.34, .36), (.15, .47), (-.15, .47), (-.34, .36)], bowl)
    quad([(-.52, -.31), (.52, -.31), (.52, -.21), (-.52, -.21)], bowl)
    quad([(-.13, .46), (.13, .46), (.33, .70), (-.33, .70)], bowl)
    quad([(-.40, .68), (.40, .68), (.40, .78), (-.40, .78)], bowl)
    coil(True)
    # The neck rises behind the rim, so the head looks back over the bowl.
    for paint, grow in ((edge, .030), (body, 0)):
        for i in range(61):
            t = i/60
            dot(-.47+.02*sin(pi*t)-.06*t, -.37-.36*t, .100-.012*t+grow, paint)
        for i in range(41):
            t = i/40
            dot(-.53+.30*t, -.745+.055*t, .118-.052*t+grow, paint)
    quad([(-.60, -.83), (-.77, -.97), (-.50, -.87)], edge)
    quad([(-.52, -.86), (-.60, -1.02), (-.41, -.84)], edge)
    for i in range(4):
        y = -.68+.10*i
        quad([(-.62, y-.04), (-.74, y), (-.62, y+.045)], edge)
    dot(-.47, -.785, .030, BARK)
    d.line([at(-.19, -.68), at(-.06, -.70)], RUST, max(1, round(.028*r)))
    d.line([at(-.06, -.70), at(.01, -.755)], RUST, max(1, round(.022*r)))
    d.line([at(-.06, -.70), at(.02, -.665)], RUST, max(1, round(.022*r)))


def smooth(width, height, draw, ground):
    """Draw four times larger and scale down for clean curves."""
    art = Image.new("RGB", (4*width, 4*height), ground)
    draw(ImageDraw.Draw(art))
    return art.resize((width, height), Image.Resampling.LANCZOS)


@cache
def badge(size=256):
    def draw(d):
        s = 4*size
        d.ellipse((2, 2, s-3, s-3), BRASS)
        d.ellipse((s*.03, s*.03, s*.97, s*.97), AMBER)
        dragon(d, s*.515, s*.53, s*.37)
    return smooth(size, size, draw, AMBER)


@cache
def wordmark():
    def draw(d):
        text(d, 2048, 318, "Lindwurm", 560, CREAM)
        text(d, 2048, 760, "A P O T H E K E", 190, CELADON)
        for side in (-1, 1):
            d.line((2048+side*1120, 764, 2048+side*1660, 764), BRASS, 14)
    return smooth(1024, 232, draw, AMBER)


def fascia(m):
    """The only lettering on the house hangs above the corner door."""
    m.framed(BRASS, (0, -.07, .43), (3.72, .14, .86), sign(wordmark), (3.64, .80), .012)
    if m.near:
        m.box(UMBER, (0, -.075, .885), (3.82, .21, .05))
        m.box(UMBER, (0, -.075, -.025), (3.82, .21, .05))


def blade(m):
    """An enamel disc on a wrought bracket, without repeating the name."""
    m.box(IRON, (0, -.58, 1.22), (.05, 1.16, .05))
    m.box(IRON, (0, -.02, 1.0), (.16, .04, .66))
    m.disc(BRASS, (0, -.72, .62), .46, .08, "+x", 40)
    face = badge()
    for side in (-1, 1):
        m.panel(face, (side*.042, -.72, .62), .90, .90, (0, 0, side*90), circle=True)
    if m.near:
        for y in (-.52, -.92):
            m.box(IRON, (0, y, 1.13), (.02, .02, .18))
        m.rail(IRON, [(0, -.04, .74), (0, -.16, 1.02), (0, -.42, 1.2)], .018)
    if m.fine:
        m.oval(BRASS, (0, -1.18, 1.22), (.045, .045, .045))
