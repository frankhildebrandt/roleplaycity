"""Klinkensiel. The sill, hoist and painted gauge use the same datum as both banks."""

from functools import lru_cache
from math import cos, sin, tau

from PIL import Image, ImageDraw

from craft import block, brace, shell, wheel
from finishes import TIDE_SPAN, fold, pile_head, piles, plates, wet_brick
from masonry import Opening, carpet, window
from roofs import gable
from signs import text
from surfaces import (BEAM, BRASS, COPPER, CREAM, GLOW, HEMP, IRON, PETROL, SAND, STEEL,
                      TAR, WINE, ZINC, driftwood, quay as brick, setts)

TEAL, RUST, YELLOW = "#1C6D68", "#A45132", "#FFCA3E"
WATER, RIB_PITCH = -1.55, 1.451


def tidal_box(m, paint, at, size, span, bevel=0, solid=None):
    """Fold the print over the front edges, keeping the same dry datum along every wall."""
    part = m.box(paint, at, size, bevel)
    x, z = fold(part)
    part.uv0[:, 0] = x/span
    part.uv0[:, 1] = .5+(WATER-z)/TIDE_SPAN
    if solid:
        m.solid(solid, at, size)
    return part


def house(m):
    side = [window(j, 2.04, 1.13, 3.45, 3) for j in (2.31, 5.692)]
    shell(m, 5.2, 8, 4.12, brick, [window(-3.29, 1.79, 1.09, 3.36, 3),
          Opening(0, 2.54, 0, 2.95), window(3.29, 1.79, 1.09, 3.36, 3)], [side, side],
          [window(-3.28), Opening(0, 1.88, 0, 2.58), window(3.28)], setts)
    gable(m, -5.2, 5.2, 0, 8, 4.25, 2.76, brick, PETROL, STEEL, .36)
    m.disc(CREAM, (0, -.048, 5.512), .823, .137, "+y", 28)
    m.disc(TAR, (0, -.128, 5.512), .683, .043, "+y", 28)
    for i in range(-3, 4):
        width = 2*(.653**2-(i*.17)**2)**.5
        m.box(TEAL, (0, -.171, 5.51+i*.17), (width, .065, .116), turn=(19, 0, 0))
    x, y = 4.11, 6.77
    m.lathe(RUST, (x, y, 4.36), [(0, 0), (.729, 0), (.494, 7.63), (.603, 7.822),
                                 (.603, 8.114), (.465, 8.114), (.395, 7.21)], sides=24)
    m.disc(TAR, (x, y, 11.659), .489, .09)
    for z in (5.66, 7.48, 9.32, 11.21, 12.09):
        m.disc(IRON, (x, y, z), .773-.031*(z-4.36), .103, sides=24)
    if m.near:
        for i in range(7):
            x = (i-3)*1.69
            m.box(SAND, (x, -.082, 4.021), (.312, .193, .292))
        for sign in (-1, 1):
            m.box(STEEL, (sign*5.49, 4, 4.162), (.173, 8.513, .138))
            m.rail(TEAL, [(sign*5.48, .048, 4.123), (sign*5.399, .048, 3.72),
                          (sign*5.399, .048, .36), (sign*5.458, -.125, .118)], .079, .13)
        if m.fine:
            for i in range(-5, 6):
                m.box(CREAM, (i*.923, -.076, 4.169), (.375, .123, .093))


def pump(m):
    """Flywheel, ribbed motor, flanged suction pipe and pressure gauge on one cast bed."""
    block(m, STEEL, (0, .116, .169), (2.351, 1.22, .338))
    m.solid("assembly", (0, 0, 1.01), (2.179, 1.616, 2.02))
    m.solid("return", (.467, .962, 1.048), (.344, .344, 2.096))
    m.disc(TEAL, (-.41, 0, .898), .553, 1.147, "+x", 28)
    m.disc(PETROL, (.468, 0, .892), .611, .707, "+y", 28)
    m.disc(BRASS, (.47, -.503, .891), .13, .57, "+y")
    wheel(m, .471, -.609, .891, .682, RUST, 8)
    m.rail(TEAL, [(.467, .126, 1.162), (.467, .126, 1.964), (.467, .962, 1.964),
                  (.467, .962, .02)], .168, .301, 16)
    m.disc(COPPER, (-.552, 0, 1.596), .045, .521, sides=10)
    m.disc(IRON, (-.552, 0, 1.864), .21, .134, "+y", 20)
    m.disc(CREAM, (-.552, -.076, 1.864), .179, .024, "+y", 20)
    if m.near:
        for i in range(8):
            m.disc(STEEL, (-.932+i*.108, 0, .898), .595, .038, "+x", 20)
        for z in (.21, 1.316):
            m.disc(IRON, (.467, .962, z), .228, .089, sides=16)
        brace(m, WINE, (-.599, 1.934), (-.516, 1.823), -.091, .019, .025)
        if m.fine:
            for i in range(9):
                a = tau*i/9
                m.disc(BRASS, (.47+.533*sin(a), -.369, .891+.533*cos(a)), .028, .041, "+y", 8)
                m.disc(TAR, (-.552+.142*sin(a), -.089, 1.864+.142*cos(a)), .011, .008, "+y", 6)


def gate(m):
    """The gate pivot is on the crossing axis. One half-turn fits the opposite face."""
    tidal_box(m, plates, (0, -2.874, -1.656), (15.54, .589, 3.296), 3*RIB_PITCH, .018, "sill")
    for sign in (-1, 1):
        x = sign*6.938
        block(m, STEEL, (x, -2.841, 2.082), (.687, .793, 5.446))
        m.box(TEAL, (x, -3.23, 2.256), (.914, .157, 5.381))
        m.box(YELLOW, (x, -2.841, .657), (.944, .963, .273))
        m.box(IRON, (x, -2.841, 4.443), (.963, 1.085, .37))
        m.oval(GLOW, (x, -2.842, 5.404), (.131, .131, .205), sides=9)
        m.disc(IRON, (x, -2.842, 5.131), .156, .193, sides=12)
        brace(m, PETROL, (x, 2.877), (sign*5.271, 4.29), -2.842, .188, .248)
        m.disc(IRON, (sign*4.85, -3.29, 2.202), .054, 4.564, sides=9)
        wheel(m, sign*4.85, -3.312, 4.55, .482, RUST)
    m.box(TEAL, (0, -2.851, 4.65), (15.082, .712, .657))
    m.solid("beam", (0, -2.851, 4.65), (15.082, .712, .657))
    if m.near:
        for z in (4.319, 5.013):
            m.box(IRON, (0, -2.843, z), (15.177, .94, .08))
        for i in range(-8, 9):
            brace(m, ZINC, (i*.76-.39, 4.351), (i*.76+.39, 4.96), -3.241, .088, .116)
        m.box(YELLOW, (0, -3.181, -.24), (13.551, .092, .127), .009)
        for i in range(-4, 5):
            tidal_box(m, plates, (RIB_PITCH*i, -3.216, -1.318), (.137, .182, 2.592), 3*RIB_PITCH, .01)
        if m.fine:
            for i in range(-29, 30):
                m.disc(BRASS, (i*.239, -3.311, 4.333), .027, .035, "+y", 6)


def walkway(m):
    """A four-metre oak span directly above the closed sill, with open ends to both banks."""
    carpet(m, driftwood, -2.278, 2.278, -8.424, 8.424, .029, (4.54, 1.34))
    for sign in (-1, 1):
        x = 2.043*sign
        m.solid(f"guard_{len(m.boxes)}", (x, 0, .55), (.179, 16.06, 1.10))
        m.box(BEAM, (sign*2.166, 0, -.103), (.263, 16.877, .254))
        m.box(HEMP, (x, 0, 1.103), (.14, 16.143, .12))
        if m.near:
            for z in (.36, .741):
                m.box(IRON, (x, 0, z), (.052, 16.142, .052))
        for i in range(-4, 5):
            m.box(TEAL, (x, i*2, .553), (.124, .131, 1.105))
            if m.fine:
                m.box(BRASS, (x, i*2, 1.173), (.166, .166, .053), .014)


def quay(m):
    """An eight-metre retaining wall. The apron and kerb conceal the graded bank edge."""
    tidal_box(m, wet_brick, (0, -.626, -1.422), (8, 1.597, 2.927), 4, solid="wall")
    m.box(SAND, (0, -.713, .087), (8, 1.604, .122))
    for index, x in enumerate((-3.937, -2, 0, 2)):
        pile = tidal_box(m, piles, (x, -1.537, -.941), (.207, .23, 2.489), .64, .012)
        if m.fine:
            pile_head(m, pile, index)
        m.box(TEAL, (x, .098, .626), (.13, .136, 1.252))
        if m.near:
            m.box(IRON, (x, -1.546, .191), (.245, .244, .134), .008)
            m.disc(BRASS, (x, .098, 1.262), .095, .061, sides=8)
    m.box(TEAL, (0, .098, 1.156), (8, .082, .085))
    if m.near:
        m.box(IRON, (0, .098, .602), (8, .047, .047))
        if m.fine:
            for i in range(-15, 16):
                m.box(STEEL, (i*.25, .098, .893), (.024, .044, .577))
    m.solid("fence", (0, .098, .612), (8, .14, 1.224))


@lru_cache
def scale():
    image = Image.new("RGB", (192, 1536), YELLOW)
    d = ImageDraw.Draw(image)
    for i in range(65):
        y = 1488-22*i
        w = 84 if i % 2 == 0 else 41
        d.rectangle((0, y-4, w, y+5), fill=TAR)
        if i % 4 == 0:
            text(d, (132, y), str(i//2), 49, TAR, 1)
    return image


def gauge(m):
    """The ten-decimetre mark meets the still water line, 1.55 m below the deck."""
    block(m, IRON, (0, 0, -.91), (.523, .146, 3.625))
    m.framed(IRON, (0, -.105, -.914), (.508, .081, 3.58), scale, (.436, 3.491))
    if m.near:
        m.box(CREAM, (0, 0, .922), (.687, .303, .098))
        m.disc(TEAL, (0, 0, 1.119), .149, .291, sides=12)
        m.disc(GLOW, (0, 0, 1.388), .121, .254, sides=12)
        if m.fine:
            m.disc(IRON, (0, 0, 1.523), .157, .044, sides=12)
            for x in (-.193, .193):
                m.disc(BRASS, (x, -.155, .776), .019, .027, "+y", 8)
