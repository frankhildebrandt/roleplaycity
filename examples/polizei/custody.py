"""Loose pieces for the cells, dimensioned for the regular Linden avatar."""

from functools import lru_cache

from PIL import Image, ImageDraw

from examples.glow import lamp
from finishes import PAINT


def pritsche(m):
    """Fixed plinth with a wipeable mattress. Its seat surface is at 47 cm."""
    m.solid("plinth", (0, 0, .235), (2.05, .844, .47))
    m.box("spruce", (0, 0, .157), (1.945, .763, .314), .035)
    m.box("ivory", (0, 0, .4), (2.025, .831, .14), .052)
    if m.lod == 2:
        return
    m.box("slate", (0, 0, .064), (1.981, .79, .111), .025)
    m.box("oak", (0, 0, .314), (2.052, .847, .069), .026)
    if not m.lod:
        m.box("maple", (0, 0, .339), (2.018, .838, .026), .009)
        for side in (-1, 1):
            m.box("sage", (side*.488, -.383, .201), (.882, .019, .089), .009)
            for x in (-.38, .38):
                m.disc("silver", (side*.488+x, -.399, .201), .014, .014, "+y", 8)


def kopfkissen(m):
    m.box("paper", (0, 0, .079), (.46, .661, .158), .072)
    if m.lod < 2:
        m.box("frost", (0, 0, .075), (.468, .669, .045), .022)
        if not m.lod:
            for x in (-.167, .167):
                m.box("cloud", (x, 0, .146), (.013, .51, .023), .006)


@lru_cache
def wool():
    image = Image.new("RGB", (192, 256), PAINT["sea"])
    draw = ImageDraw.Draw(image)
    for x in range(0, 192, 6):
        draw.line((x, 0, x, 256), "#3288a1")
    for x in (21, 157):
        for dx, width, colour in ((0, 3, "gold"), (7, 8, "ivory")):
            draw.rectangle((x+dx, 0, x+dx+width, 255), PAINT[colour])
    for y in range(0, 256, 6):
        draw.line((0, y, 191, y), "#2c8099")
    return image


def wolldecke(m):
    m.box("sea", (0, 0, .051), (.539, .779, .102), .027)
    if m.lod < 2:
        m.panel(wool(), (0, 0, .052*2), .481, .721, (-90, 0, 0))
        m.box("teal", (0, 0, .052), (.546, .788, .025), .009)
        if not m.lod:
            for side in (-1, 1):
                for x, w, colour in ((-.18, .012, "gold"), (-.158, .024, "ivory"),
                                     (.16, .012, "gold"), (.182, .024, "ivory")):
                    for low, high in ((.0225, .0395), (.0645, .0835)):
                        m.box(colour, (x, side*.389, (low+high)/2), (w, .01, high-low))


def sanitaermodul(m):
    """One stainless combination fixture, with a recessed hand basin and rounded bowl."""
    m.solid("unit", (0, 0, .523), (.682, .918, 1.046))
    m.box("steel", (0, .242, .468), (.659, .429, .936), .046)
    m.box("slate", (0, .406, .533), (.673, .099, 1.066), .036)
    if m.lod == 2:
        m.box("silver", (0, -.205, .192), (.418, .508, .384))
        return
    m.lathe("silver", (0, -.203, 0), [(.143, .007), (.152, .18), (.23, .313),
                                      (.238, .376), (.194, .385), (.144, .259)], 24)
    m.disc("slate", (0, -.203, .253), .158, .019)
    m.disc("silver", (0, -.203, .377), .241, .019)
    m.disc("slate", (0, -.203, .39), .184, .014)
    m.lathe("white", (0, -.203, 0), [(.241, .379), (.239, .414), (.211, .428),
                                     (.177, .423), (.17, .393)], 24)
    m.box("silver", (0, .191, .93), (.683, .38, .061), .025)
    m.oval("slate", (0, .168, .962), (.243, .132, .012))
    if not m.lod:
        m.oval("frost", (0, .168, .969), (.211, .104, .011))
        m.disc("steel", (0, .18, .98), .028, .009)
        m.box("silver", (0, .328, 1.024), (.104, .151, .076), .017)
        m.disc("blue", (.158, .346, 1.015), .028, .051, "+y")
        m.disc("slate", (0, .023, .704), .062, .026, "+y")
        m.disc("silver", (0, .003, .704), .048, .022, "+y")
        m.box("slate", (0, .236, .061), (.668, .455, .099), .017)


def sichtschutz(m):
    m.solid("screen", (0, 0, .792), (1.175, .104, 1.584))
    m.box("spruce", (0, 0, .802), (1.174, .094, 1.564), .043)
    if m.lod < 2:
        m.box("sage", (0, 0, .811), (1.08, .104, 1.41), .029)
        m.box("maple", (0, 0, 1.562), (1.155, .111, .057), .022)
        if not m.lod:
            m.box("ivory", (0, 0, 1.191), (1.084, .111, .023))
            for x in (-.472, .472):
                m.box("slate", (x, 0, .071), (.124, .143, .142), .015)


LAMP = lamp("sun")


def zellenlicht(m):
    """Split the flush diffuser at the two retaining straps. The underside is one surface."""
    m.box("navy", (0, 0, .11625), (1.014, .421, .0445), .02)
    if m.lod < 2:
        m.box("steel", (0, 0, .076), (.955, .37, .036), .016)
    if m.lod:
        height = .058 if m.lod == 1 else .094
        m.box(LAMP, (0, 0, height/2), (.911, .32, height))
        return
    m.box(LAMP, (0, 0, .029), (.741, .32, .058))
    for sign in (-1, 1):
        m.box("spruce", (sign*.385, 0, .029), (.029, .333, .058))
        m.box(LAMP, (sign*.4275, 0, .029), (.056, .32, .058))
