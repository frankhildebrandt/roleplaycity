"""Timber paling, arched letterbox, enamel number plate and a bronze-lit parcel column."""

from functools import cache
from math import cos, pi, sin

import greenware as gw
from PIL import Image, ImageDraw

from finishes import BERRY, BRASS, CHALK, FOG, GOLD, GREEN, HONEY, INK, LAMP, LINEN, OAK, ONYX, TIDE, ZINC


@cache
def porcelain():
    image = Image.new("RGB", (192, 192), CHALK)
    pen = ImageDraw.Draw(image)
    pen.rounded_rectangle((4, 4, 187, 187), radius=17, outline=TIDE, width=6)
    pen.rounded_rectangle((16, 16, 175, 175), radius=9, outline=INK, width=2)
    for x in (28, 163):
        for y in (28, 163):
            pen.ellipse((x-4, y-4, x+4, y+4), BRASS)
    pen.polygon(((57, 48), (139, 48), (139, 60), (98, 145), (75, 145), (121, 62),
                 (70, 62), (64, 77), (53, 77)), GREEN)
    pen.polygon(((68, 96), (122, 96), (117, 104), (64, 104)), GREEN)
    for i in range(3):
        x = 56+27*i
        pen.line([(x, 165), (x+10, 159), (x+21, 165), (x+26, 165)], TIDE, 4)
    return image


@cache
def bronze():
    image = Image.new("RGB", (256, 192), INK)
    pen = ImageDraw.Draw(image)
    pen.polygon(((45, 54), (76, 33), (91, 33), (91, 158), (73, 158),
                 (73, 54), (45, 73)), GOLD)
    pen.line((51, 154, 110, 154), GOLD, 9)
    pen.arc((126, 28, 232, 161), 143, 281, GOLD, 17)
    pen.ellipse((126, 73, 215, 161), GOLD)
    pen.ellipse((143, 89, 198, 145), INK)
    return image


def postbox(m):
    """The curved shell wraps an enamel flap. A raised flag marks outgoing post."""
    m.solid("letterbox", (0, 0, .66), (.34, .432, 1.32))
    m.box(CHALK, (0, .075, .653), (.133, .143, .666), .009)
    m.box(GREEN, (0, .075, .16), (.188, .197, .32), .012)
    m.box(OAK, (0, -.035, 1.016), (.383, .536, .06), .012)
    n = m.sides(22)
    outline = [(-.166, 0), (.166, 0)] + [(.166*cos(i*pi/n), .194+.166*sin(i*pi/n)) for i in range(n+1)]
    m.put(GREEN, gw.loft([outline], .476, at=(0, .207, 1.046), turn=(90, 0, 0)))
    m.framed(GREEN, (0, -.056, .758), (.343, .055, .343), porcelain, (.316, .316), .008)
    if m.near:
        m.box(BERRY, (.187, -.152, 1.375), (.024, .031, .348), .007)
        m.box("#CB483D", (.187, -.091, 1.519), (.028, .129, .097), .011)
        m.box(BRASS, (0, -.297, 1.344), (.112, .057, .025), .005)
        m.box(ONYX, (0, -.276, 1.232), (.238, .014, .037))
        m.box(CHALK, (0, -.314, 1.244), (.172, .073, .012), turn=(21, 0, 0))
        if m.fine:
            m.disc(HONEY, (.188, -.152, 1.217), .032, .046, "+x", 10)
            m.rail(FOG, [(x*.932, -.273, 1.068+z*.873) for x, z in outline], .007, sides=5)
            m.box(CHALK, (0, .165, .849), (.086, .072, .322), .012, (-29, 0, 0))


def column(m):
    """Flush mail slot over a separate timber parcel door with a hidden strip light."""
    m.solid("column", (0, 0, .686), (.814, .384, 1.372))
    m.box(ONYX, (0, 0, .646), (.814, .384, 1.292), .014)
    m.box(OAK, (0, -.217, .388), (.717, .05, .638), .019)
    m.box(BRASS, (0, -.016, 1.332), (.845, .454, .08), .019)
    m.framed(INK, (0, -.207, .955), (.70, .03, .418), bronze, (.473, .355))
    if m.near:
        m.box(LAMP, (0, -.253, 1.288), (.591, .064, .023))
        m.box(BRASS, (0, -.235, 1.199), (.64, .074, .063), .012)
        m.box(ONYX, (0, -.272, 1.17), (.49, .028, .037))
        for i in range(7):
            m.box(INK, ((i-3)*.089, -.244, .388), (.008, .005, .603))
        if m.fine:
            m.disc(INK, (.278, -.253, .574), .028, .031, "+y", 16)
            m.box(GOLD, (.278, -.271, .574), (.005, .006, .027))
            for x in (-.302, .302):
                m.disc(BRASS, (x, -.225, .944), .011, .007, "+y", 8)


def pickets(m):
    """A low undulating row with a shared end post. Keep the gaps open to the roses."""
    m.solid("paling", (0, 0, .362), (2.29, .12, .724))
    for z in (.211, .587):
        m.box(FOG, (0, .032, z), (2.25, .055, .078))
    m.box(CHALK, (-1.145, .01, .434), (.114, .114, .868), .009)
    m.box(LINEN, (-1.145, .01, .886), (.141, .141, .036), .008)
    count = 13 if m.near else 9
    for i in range(1, count+1):
        u = i/(count+1)
        x, h = (u-.5)*2.29, .795+.086*cos(2*pi*u)
        r = .049 if m.near else .062
        board = [(-r, .049), (r, .049), (r, h-.084), (0, h), (-r, h-.084)]
        m.put(CHALK, gw.loft([board], .032, at=(x, .004, 0), turn=(90, 0, 0)))
        if m.fine:
            for z in (.211, .587):
                m.panel(ZINC, (x, -.03, z), .012, .012)
    if m.near:
        m.oval(CHALK, (-1.145, .01, .944), (.064, .064, .073))


def flowerbed(m):
    """Folded limestone coping on a long planter with recessed oak battens."""
    m.solid("bed", (0, 0, .246), (3.478, .757, .492))
    m.box(INK, (0, 0, .044), (3.357, .61, .088))
    m.box(LINEN, (0, 0, .262), (3.443, .718, .348), .023)
    for side in (-1, 1):
        m.box(FOG, (0, side*.331, .464), (3.512, .111, .056), .012)
        m.box(FOG, (side*1.697, 0, .464), (.118, .551, .056), .011)
    m.box("#654333", (0, 0, .444), (3.276, .551, .016))
    if m.near:
        m.box(INK, (1.162, -.371, .276), (1.003, .024, .297))
        for i in range(13 if m.fine else 7):
            x = .726+i*(.073 if m.fine else .146)
            m.box(OAK, (x, -.396, .276), (.047, .026, .283))
