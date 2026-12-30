"""Articulated ring lamp, supply cabinet and removable pen, pigment and ink-cup tray."""

from math import cos, pi, sin

from PIL import Image, ImageDraw

from examples.glow import lamp as lit
from finishes import BLOOM, BRASS, GOLD, INK, LEAF, PAPER, RED, STEEL, TIDE, WHITE


def lamp(m):
    """Centre the diffuser 80 cm forward of the standard, at 1.93 m."""
    m.solid("base", (0, 0, .745), (.416, .416, 1.49))
    m.solid("arm", (0, -.446, 1.732), (.136, .937, .609))
    m.solid("ring", (0, -.8, 1.935), (.435, .434, .066))
    m.disc(INK, (0, 0, .032), .226, .064, sides=24)
    m.disc(STEEL, (0, 0, .743), .031, 1.374, sides=12)
    m.disc(INK, (0, 0, .506), .048, .91, sides=12)
    path = [(0, 0, 1.42), (0, -.155, 2.039), (0, -.551, 1.963)]
    m.rail(INK, path, .032, .046)
    for point in path:
        m.disc(BRASS, point, .061, .104, "+x", 16)
    m.lathe(INK, (0, -.8, 1.902), [(.175, .007), (.176, .057), (.215, .069),
                                  (.232, .041), (.229, .007), (.175, .007)], sides=48 if m.fine else 36)
    m.lathe(lit(WHITE), (0, -.8, 1.896), [(.18, .017), (.18, 0), (.224, 0), (.224, .017)], sides=48 if m.fine else 36)
    if m.near:
        m.disc(BRASS, (0, 0, .065), .206, .017, sides=24)
        m.disc(BRASS, (0, 0, .92), .055, .035, sides=12)
        m.rail(STEEL, [(.045, y, z-.048) for _, y, z in path], .012, .023)
        m.rail(INK, [(0, -.542, 1.963), (0, -.6, 1.94)], .022)
    if m.fine:
        for point in path:
            m.disc(STEEL, point, .033, .117, "+x", 16)
            m.disc(INK, point, .017, .124, "+x", 8)
        for i in range(16):
            a = i*pi/8
            m.disc(lit("#FFF6C5"), (.201*cos(a), -.8+.201*sin(a), 1.895), .015, .006, sides=8)


def brushed():
    """Short, overlapping brush marks run along the steel worktop."""
    image = Image.new("RGB", (192, 128), STEEL)
    d = ImageDraw.Draw(image)
    for i in range(240):
        x, y = 31*i % 241 - 64, 13*i % 128
        d.line((x, y, x+48, y), "#8ca3ab" if i % 3 else "#778d95")
    return image


def cabinet(m):
    m.solid("body", (0, 0, .451), (.73, .508, .902))
    m.box(INK, (0, 0, .068), (.648, .436, .136), .019)
    m.box("#30424A", (0, 0, .495), (.705, .486, .75), .023)
    worktop = m.box(STEEL, (0, 0, .879), (.76, .541, .046), .013)
    if m.fine:
        m.top(worktop, brushed)
    if m.near:
        for z, h in ((.295, .288), (.547, .188), (.747, .182)):
            m.box(INK, (0, -.252, z), (.671, .032, h), .01)
            if m.fine:
                m.rail(BRASS, [(-.119, -.264, z+.038), (-.119, -.305, z+.038),
                               (.119, -.305, z+.038), (.119, -.264, z+.038)], .011, .019)
            else:
                m.box(BRASS, (0, -.29, z+.038), (.239, .046, .023))
        for x in (-.363, .363):
            m.box(INK, (x, .002, .925), (.026, .517, .057))
        m.box(INK, (0, .247, .93), (.696, .021, .068))
    if m.fine:
        for i in range(-3, 4):
            for x in (-.355, .355):
                m.box(INK, (x, i*.052, .65), (.009, .019, .193), .003)


def pigments(m):
    """A graduated bank of capped pigment bottles."""
    for i, colour in enumerate((INK, RED, BLOOM, GOLD, LEAF, TIDE, STEEL)):
        x = (i-3)*.082
        if not m.near:
            m.box(colour, (x, 0, .075), (.071, .07, .15))
            continue
        sides = 14 if m.fine else 12
        m.lathe(INK, (x, 0, 0), [(.03, 0), (.034, .01), (.034, .119),
                                 (.018, .139), (.018, .155)], sides=sides)
        m.disc(colour, (x, 0, .079), .035, .075, sides=sides)
        m.disc(PAPER, (x, 0, .044), .0356, .014, sides=sides)
        m.disc(INK, (x, 0, .159), .02, .023, sides=12)
        if m.fine:
            m.lathe(colour, (x, 0, .169), [(.012, 0), (.007, .019), (.004, .028)], sides=10)
            m.disc(GOLD, (x, -.035, .085), .011, .004, "+y", 8)


def pen(m):
    """Separate steel tray with a rotary handpiece and a row of single-use cups."""
    m.box(STEEL, (0, 0, .009), (.359, .216, .018), .006)
    m.box(PAPER, (0, 0, .019), (.337, .197, .002))
    if m.fine:
        for x in (-.174, .174):
            m.box(STEEL, (x, 0, .021), (.009, .205, .016), .003)
        m.disc(STEEL, (-.1, -.033, .041), .018, .018, "+x", 16)
        m.disc(INK, (-.11, -.033, .041), .009, .009, "+x", 12)
    m.disc(INK, (-.021, -.033, .041), .021, .164, "+x", 14)
    m.disc(BRASS, (.036, -.033, .041), .023, .048, "+x", 14)
    if m.near:
        m.disc(STEEL, (.074, -.033, .041), .008, .028, "+x", 10)
        m.disc(INK, (.097, -.033, .041), .002, .018, "+x", 8)
        for i, colour in enumerate((INK, RED, GOLD, TIDE)):
            x = -.091+i*.052
            m.disc(WHITE, (x, .054, .034), .021, .028, sides=12)
            m.disc(colour, (x, .054, .049), .016, .002, sides=12)
    if m.fine:
        for i in range(5):
            m.disc(INK, (.017+i*.009, -.033, .041), .0235, .003, "+x", 16)
