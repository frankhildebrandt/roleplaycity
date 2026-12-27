"""Demonstration bench with vice and nest box, plus the timber cutting service."""

from math import cos, degrees, sin, tau

from beratung import mast
from printshop import (BIRCH, BLACK, BLUE, DARK, DEEP, GOLD, OAK, PETROL, RED, SILVER, STEEL, WALNUT,
                       WHITE, label, ruler, striped, wood)
from werkzeug import drill, hammer


def base(m, width):
    m.solid("tisch", (0, .478, 0), (width, .956, 1.094))
    m.box(OAK, (0, .89, 0), (width, .132, 1.094), top=wood(), front=ruler(width), back=wood(OAK))
    for x in (-width / 2 + .207, width / 2 - .207):
        for z in (-.413, .413):
            m.box(DEEP, (x, .421, z), (.131, .842, .135))
            if m.lod < 2:
                m.box(GOLD, (x, .122, z), (.144, .244, .149))
    m.box(PETROL, (0, .209, 0), (width - .309, .088, .949))
    if m.lod < 2:
        for x in (-.579, .579):
            m.box(DARK, (x, .532, .414), (.064, .594, .051))
    if m.lod == 0:
        for i in range(4):
            m.box(BIRCH if i % 2 else OAK, (.03 * i, .303 + i * .112, .03),
                  (width - .706, .1, .61), front=wood(BIRCH))


def nest(m, at):
    """A sloping roof, black flight hole and a perch make the workshop project legible."""
    with m.frame(at):
        m.box(BIRCH, (0, .217, 0), (.314, .434, .296), front=wood(BIRCH, True))
        for s in (-1, 1):
            m.face(BIRCH, ((-.156 * s, .433, .147 * s), (.156 * s, .433, .147 * s), (0, .588, .147 * s)))
            with m.frame((s * .096, .506, 0), roll=-s * 43):
                m.box(PETROL, (0, 0, 0), (.295, .038, .38), top=wood(PETROL))
        m.bar(WALNUT, (0, .306, .143), (0, .306, .159), .064, 14)
        m.bar(BLACK, (0, .306, .159), (0, .306, .165), .05, 14)
        m.bar(OAK, (0, .19, .145), (0, .19, .252), .016)
        m.box(OAK, (0, .019, 0), (.377, .038, .354), top=wood())


def vice(m):
    m.disc(BLUE, (0, .045, 0), .162, .09)
    m.box(BLUE, (0, .137, 0), (.286, .136, .208))
    for x in (-.13, .13):
        m.box(BLUE, (x, .187, 0), (.079, .124, .257))
        m.box(SILVER, (x, .257, 0), (.089, .042, .266))
    m.bar(STEEL, (-.217, .146, 0), (.274, .146, 0), .039, 10)
    m.bar(SILVER, (.244, .051, -.091), (.244, .251, .099), .014)
    m.box(OAK, (0, .298, 0), (.171, .115, .65), top=wood(OAK, True))


def werkbank(m):
    base(m, 3.399)
    m.box(DEEP, (0, .533, .459), (1.678, .394, .074), front=label("Nistkasten", PETROL, WHITE))
    if m.lod == 2:
        return
    nest(m, (.178, .956, -.071))
    with m.frame((-1.064, .956, .074)):
        vice(m)
    drill(m, (1.166, .956, .078), RED)
    if not m.lod:
        with m.frame((.727, 1.001, -.201), pitch=-90, yaw=12):
            hammer(m, (0, 0, 0))
        for j in range(3):
            m.box(BIRCH, (-.374, .984 + j * .056, .081), (.323, .056, .619), top=wood())


def blade(m):
    """Model the preview saw with the blade behind a fixed upper shroud."""
    m.bar(SILVER, (-.044, .415, 0), (.044, .415, 0), .328, 26)
    m.bar(GOLD, (-.118, .492, 0), (.118, .492, 0), .329, 24)
    m.bar(DARK, (-.139, .415, 0), (.149, .415, 0), .127, 16)
    m.bar(GOLD, (-.159, .415, 0), (.169, .415, 0), .068, 12)
    m.rail(DARK, [(0, .646, -.213), (0, .828, -.124), (0, .893, .281), (0, .752, .321)], .047)
    if not m.lod:
        for i in range(15):
            angle = tau * (.29 + i / 33)
            with m.frame((0, .415 + .328 * cos(angle), .328 * sin(angle)), pitch=degrees(angle)):
                m.box(STEEL, (0, 0, 0), (.047, .036, .037))


def zuschnitt(m):
    base(m, 4.693)
    mast(m, "Holzzuschnitt", 2.235, .955, -.467)
    m.solid("saege", (0, 1.473, 0), (.812, 1.034, .833))
    m.box(DARK, (0, 1.034, 0), (.846, .156, .852), front=striped())
    m.disc(STEEL, (0, 1.12, 0), .383, .048, 20)
    m.bar(PETROL, (0, 1.127, -.38), (0, 1.609, -.265), .095, 10)
    with m.frame((0, 1.093, -.02)):
        blade(m)
    for x in (-1.302, 1.302):
        m.box(DARK, (x, 1.047, -.034), (1.631, .182, .543))
        m.box(BIRCH, (x, 1.219, -.029), (1.756, .162, .417), front=wood(), top=wood())
    if m.lod == 0:
        for x in (-1.86, -.848, .848, 1.86):
            m.box(RED, (x, 1.133, -.321), (.064, .363, .039))
        m.box(PETROL, (0, .56, .453), (2.62, .357, .055),
              front=label("Maße in mm   ·   Auftrag hier abgeben", PETROL, WHITE, (576, 80)))
