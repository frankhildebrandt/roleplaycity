"""Painted enamel signs. The spool and its loose gold thread recur throughout the shop."""

from functools import cache
from math import cos, sin, tau

from PIL import Image, ImageDraw, ImageFont

from examples.glow import sign
from materials import CORAL, FIR, GOLD, HONEY, INK, IVORY, JADE, OAK, PAPER, WINE
from shell import DOORS


@cache
def font(size, serif):
    names = ("Georgia Bold Italic.ttf", "DejaVuSerif-BoldItalic.ttf") if serif else (
        "Arial Bold.ttf", "DejaVuSans-Bold.ttf")
    for name in names:
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def text(draw, x, y, label, size, colour, *, serif=False):
    face = font(size, serif)
    l, t, r, b = face.getbbox(label)
    draw.text((x-(r+l)/2, y-(t+b)/2), label, font=face, fill=colour)


def spool(d, x, y, r):
    def bar(x0, y0, x1, y1, fill):
        d.rounded_rectangle((x+x0*r, y+y0*r, x+x1*r, y+y1*r), round(.07*r), fill)
    d.ellipse((x-r, y-r, x+r, y+r), PAPER, GOLD, round(r*.06))
    bar(-.45, -.49, .37, .49, CORAL)
    for sign in (-1, 1):
        bar(-.56, sign*.51-.085, .48, sign*.51+.085, INK)
        bar(-.13, sign*.64-.064, .05, sign*.64+.064, INK)
    for j in range(5):
        d.line((x-.45*r, y+(-.37+.17*j)*r, x+.37*r, y+(-.29+.17*j)*r), WINE, round(r*.05))
    d.arc((x-.28*r, y-.27*r, x+.74*r, y+.33*r), -100, 145, INK, round(r*.036))
    d.line((x-.39*r, y+.729*r, x+.61*r, y-.624*r), GOLD, round(r*.071))


@cache
def wordmark():
    art = Image.new("RGB", (1024, 240), INK)
    d = ImageDraw.Draw(art)
    spool(d, 133, 120, 94)
    text(d, 614, 92, "Zweitfaden", 124, IVORY, serif=True)
    text(d, 616, 192, "S E C O N D H A N D", 41, GOLD)
    for x in range(275, 405, 20):
        for u in (x, 1218-x):
            d.line((u, 192, u+10, 192), CORAL, 4)
    return art


def fascia(m):
    m.framed(GOLD, (0, -.096, .52), (4.12, .192, 1.04), sign(wordmark), (4.05, .97), .014)
    if m.near:
        m.box(INK, (0, -.086, 1.063), (4.22, .265, .046))
        m.box(INK, (0, -.086, -.023), (4.22, .265, .046))
    if m.fine:
        for i in (-1.79, 1.79):
            m.box(FIR, (i, .112, .515), (.125, .24, .834))


@cache
def badge():
    art = Image.new("RGB", (256, 256), INK)
    spool(ImageDraw.Draw(art), 128, 128, 119)
    return art


def blade(m):
    """The backplate sits on the shopfront. The two enamel faces look along the pavement."""
    m.box(INK, (0, -.61, 1.33), (.09, 1.22, .089))
    m.box(INK, (0, -.045, 1.08), (.21, .09, .84))
    m.disc(INK, (0, -.77, .597), .494, .114, "+x", 36)
    for side in (-1, 1):
        m.panel(badge(), (side*.058, -.77, .597), .973, .973, (0, 0, side*90), circle=True)
        m.box(GOLD, (0, -.77+side*.185, 1.16), (.041, .041, .28))
    if m.near:
        m.rail(INK, [(0, -.05, .79), (0, -.45, 1.315)], .031)
    if m.fine:
        m.oval(GOLD, (0, -1.237, 1.33), (.074, .074, .074), sides=16)


def signs(m):
    for x, label, colour in zip(DOORS, ("WC", "UMKLEIDE", "LAGER"), (JADE, CORAL, GOLD)):
        art = Image.new("RGB", (384, 88), INK)
        d = ImageDraw.Draw(art)
        d.ellipse((19, 19, 69, 69), colour)
        for u in (38, 50):
            for v in (38, 50):
                d.ellipse((u-3, v-3, u+3, v+3), INK)
        text(d, 222, 44, label, 46, IVORY)
        m.framed(HONEY, (x, 10.461, 2.829), (1.67, .078, .41), art, (1.624, .368), .006)
        if m.near:
            m.box(FIR, (x, 10.461, 3.06), (1.72, .106, .052))


@cache
def chalk():
    art = Image.new("RGB", (384, 480), INK)
    d = ImageDraw.Draw(art)
    text(d, 192, 67, "Neu da!", 71, GOLD, serif=True)
    for i, caption in enumerate(("JEANS", "KLEIDER", "STRICK")):
        text(d, 192, 168+57*i, caption, 37, IVORY)
    for i in range(12):
        a = i*tau/12
        x, y = 192+48*cos(a), 390+48*sin(a)
        d.ellipse((x-13, y-13, x+13, y+13), CORAL if i % 2 else PAPER)
    d.ellipse((167, 365, 217, 415), GOLD)
    return art


def board(m):
    m.framed(OAK, (0, -.144, .663), (.746, .082, .934), chalk(), (.658, .832), .012)
    for s in (-1, 1):
        m.box(HONEY, (.349*s, -.148, .56), (.069, .092, 1.12))
        m.box(OAK, (.349*s, .068, .548), (.069, .072, 1.15), turn=(19, 0, 0))
        if m.near:
            m.disc(GOLD, (.349*s, -.202, 1.077), .021, .021, "+y", 10)
    m.solid("frame", (0, .027, .562), (.76, .478, 1.124))
