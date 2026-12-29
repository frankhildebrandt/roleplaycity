"""Lüttentanz. A fabric bandstand, a star inlaid dance floor and staffed fair booths."""

from math import cos, sin, tau

import greenware as gw

from craft import block, brace, sheet
from masonry import carpet
from surfaces import (BEAM, BRASS, CREAM, DECK, GLOW, HEMP, IRON, PETROL, SOAP, STEEL,
                      boards, driftwood)

CORAL, BLUE, MINT = "#B33732", "#17546A", "#298D84"


def flag(m, height):
    m.disc(IRON, (0, 0, height+.554), .039, 1.261, sides=8)
    m.oval(BRASS, (0, 0, height+1.191), (.095, .095, .095), sides=9)
    sheet(m, CORAL, [(0, 0, height+1.09), (.714, .11, height+.992),
                     (.714, .11, height+.673), (0, 0, height+.516)])
    sheet(m, CORAL, [(.714, .11, height+.992), (1.64, -.083, height+.757),
                     (.714, .11, height+.673)])


def mast(m):
    m.solid("mast", (0, 0, 2.06), (.298, .298, 4.12))
    m.disc(CREAM, (0, 0, 2.045), .118, 4.09, sides=12)
    m.disc(MINT, (0, 0, .344), .167, .688, sides=12)
    flag(m, 4.1)
    if m.near:
        for i in range(6):
            m.disc(CORAL, (0, 0, .851+.548*i), .12, .195, sides=12)
        m.disc(BRASS, (0, 0, 4.091), .194, .141, sides=12)
        if m.fine:
            m.oval(GLOW, (0, 0, 3.881), (.172, .172, .149))


def stage(m):
    """A striped tent roof spans the apron, with a walk-on opening across the front."""
    carpet(m, boards, -5.3, 5.3, -3.4, 3.4, .034)
    for sign in (-1, 1):
        block(m, BLUE, (5.09*sign, 0, .531), (.169, 6.55, 1.062))
        for y in (-3.21, 0, 3.21):
            block(m, CREAM, (5.09*sign, y, 1.888), (.19, .191, 3.776))
        if m.near:
            m.box(HEMP, (5.09*sign, 0, 1.091), (.222, 6.694, .078))
            brace(m, CORAL, (sign*5.09, 2.635), (sign*4.05, 3.753), -3.203, .105, .144)
    block(m, BLUE, (0, 3.248, 1.854), (10.318, .176, 3.708))
    m.box(BEAM, (0, -3.245, 3.632), (10.318, .21, .324))
    for x in (-1.696, 1.696):
        m.box(IRON, (x, -3.47, 3.542), (.09, .618, .074))
        m.box(IRON, (x, -3.726, 3.448), (.09, .082, .247))
    m.solid("awning", (0, 0, 3.62), (10.51, 6.621, .227))
    if m.near:
        for i in range(-9, 10):
            x = i*.51
            m.box(MINT if i % 2 else PETROL, (x, 3.12, 1.886), (.46, .116, 3.687))
            if m.fine:
                m.disc(BRASS, (x, 3.037, 3.054+.51*cos(i*.66)), .061, .041, "+y", 8)
    edge = []
    for side in (-1, 1):
        edge.extend((i*1.1*side, 3.682*side) for i in range(-5, 5))
        edge.extend((5.5*side, i*3.682/4*side) for i in range(4, -4, -1))
    peak = 6.82
    for i, (x, y) in enumerate(edge):
        u, v = edge[(i+1) % len(edge)]
        paint = CREAM if i % 2 else CORAL if i % 4 else MINT
        a, b = (x, y, 3.815), (u, v, 3.815)
        c, d = (u*.445, v*.445, 4.804), (x*.445, y*.445, 4.804)
        sheet(m, paint, [a, b, c, d])
        sheet(m, paint, [d, c, (0, 0, peak)])
        if m.near:
            sheet(m, paint, [a, b, (u, v, 3.506), ((x+u)/2, (y+v)/2, 3.217), (x, y, 3.506)])
            if m.fine:
                m.rail(HEMP, [a, d, (0, 0, peak)], .017, sides=5)
                m.oval(GLOW, ((x+u)/2, (y+v)/2, 3.19), (.067, .067, .071), sides=6)
    flag(m, peak)


def dance(m):
    """Flush thresholds on all sides keep the entire parquet accessible."""
    carpet(m, boards, -5.414, 5.414, -4.802, 4.802, .024)
    for sign in (-1, 1):
        carpet(m, BLUE, -5.408, 5.408, sign*4.659-.142, sign*4.659+.142, .027)
        carpet(m, BLUE, sign*5.268-.14, sign*5.268+.14, -4.517, 4.517, .027)
    if m.near:
        for i in range(16):
            a, b = tau*i/16, tau*(i+1)/16
            p, q = (2.51, .92) if i % 2 == 0 else (.92, 2.51)
            points = [(0, 0, .029), (p*cos(a), p*sin(a), .029), (q*cos(b), q*sin(b), .029)]
            m.put(HEMP if i % 2 else BEAM, gw.mesh(points, [(0, 1, 2)]))
        if m.fine:
            for i in range(16):
                a, b = tau*i/16, tau*(i+1)/16
                points = [(r*cos(t), r*sin(t), .029) for r, t in
                          ((2.78, a), (2.901, a), (2.901, b), (2.78, b))]
                m.put(CREAM, gw.mesh(points, [(0, 1, 2), (2, 3, 0)]))


def booth(m):
    """Open rear entrance behind the service counter, with one full side passage."""
    carpet(m, driftwood, -1.984, 1.984, -1.376, 1.42)
    block(m, PETROL, (0, -1.045, .476), (3.915, .538, .952))
    m.box(DECK, (0, -1.076, .994), (4.064, .759, .084), .017)
    for side in (-1, 1):
        for y in (-1.145, 1.214):
            block(m, BEAM, (side*1.892, y, 1.315), (.135, .166, 2.63))
        brace(m, MINT, (0, 3.561), (2.246*side, 2.578), .008, .124, 3.466)
        brace(m, CREAM, (0, 3.555), (2.267*side, 2.562), -1.753, .185, .129)
        block(m, BLUE, (side*1.386, 1.263, 1.202), (1.124, .096, 2.404))
        if m.near:
            brace(m, DECK, (side*1.893, 2.007), (side*1.296, 2.667), -1.166, .098)
    m.box(BEAM, (0, -1.152, 2.611), (3.952, .144, .184))
    for x in (-1.06, 1.06):
        m.box(IRON, (x, -1.439, 2.587), (.076, .501, .079))
    m.solid("roof", (0, 0, 2.65), (3.914, 2.687, .147))
    if m.near:
        for i in range(-7, 8):
            x = .255*i
            m.box(CORAL if i % 2 else CREAM, (x, -1.327, .515), (.246, .033, .846))
            if m.fine:
                m.box(BRASS, (x, -1.345, .821), (.116, .012, .116), turn=(0, 45, 0))


def tins(m):
    for line in range(3):
        for i in range(3-line):
            x, z = (i-1+.5*line)*.177, .116+line*.232
            m.disc(CORAL if line != 1 else BLUE, (x, 0, z), .086, .228, sides=16)
            if m.near:
                for h in (-.099, .099):
                    m.disc(SOAP, (x, 0, z+h), .089, .028, sides=12)
                if m.fine:
                    m.disc(CREAM, (x, 0, z), .087, .054, sides=16)
    for i in range(3):
        m.oval(HEMP, (.632+.175*i, -.073, .082), (.082, .082, .082), sides=10)


def griddle(m):
    block(m, STEEL, (0, 0, .059), (.484, .429, .118))
    m.disc(IRON, (0, 0, .131), .204, .052)
    m.disc(IRON, (0, .2, .348), .204, .056, "+y")
    m.disc(BRASS, (0, 0, .161), .178, .027)
    if m.near:
        m.rail(BEAM, [(-.081, .2, .518), (-.081, .2, .61),
                      (.081, .2, .61), (.081, .2, .518)], .021, .04)
        if m.fine:
            for i in range(-3, 4):
                length = 2*(.17**2-(i*.044)**2)**.5
                m.box(DECK, (i*.044, 0, .177), (.009, length, .009))
                m.box(DECK, (0, i*.044, .177), (length, .009, .009))
                m.box(STEEL, (i*.044, .168, .348), (.011, .012, length))
