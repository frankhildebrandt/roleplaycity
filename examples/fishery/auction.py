"""Losflut. A northlight shed, two banks of bidders and a working-scale display."""

from dock import BONE, BRASS, GLASS, INK, IRON, OAK, SEA, TEAL, ZINC
from examples.gaengeviertel.surfaces import boards, quay
from fish import FRESH, fish
import paint


def roof(m):
    for i in range(3):
        left = -9.6+i*6.4
        right = left+6.4
        m.beam(TEAL, (left-.14, 7.3, 5.57), (right+.12, 7.3, 8.19), 15.62, .18)
        m.box(GLASS, (right, 7.3, 6.85), (.11, 14.6, 2.45))
        for y in (.02, 14.58):
            m.face(SEA, (left, y, 5.56), (right, y, 5.56), (right, y, 8.17))
            if m.near:
                m.beam(BONE, (left, y, 5.58), (right, y, 8.15), .22, .165)
                m.box(BONE, (right, y, 6.87), (.18, .19, 2.57))
                for k in range(1, 5):
                    m.box(TEAL, (left+k*1.28, y, 5.58+k*.25), (.069, .11, k*.49))
        if not m.near:
            continue
        for y in (1, 6, 11, 14):
            m.box(IRON, (left+3.2, y, 5.405), (6.43, .148, .183))
            m.box(BONE, (right, y, 6.81), (.14, .14, 2.62))
            m.beam(IRON, (left+3, y, 5.41), (right-.15, y, 7.96), .092)
        if m.fine:
            for j in range(13):
                y = .4+j*1.15
                m.beam(SEA, (left, y, 5.735), (right, y, 8.309), .069, .055)
                m.box(ZINC, (right, y, 6.903), (.156, .065, 2.346))


def walkway(m, side):
    """Cover both ends of a bank, keeping the diagonal of the island's terrain grid."""
    for front, back, first, last in ((1, 3, 0, .14), (9, 11, .14, 0)):
        for x in range(3, 9, 2):
            left, right = sorted((side*x, side*(x+2)))
            a = (left, front, .027+(abs(left)-3)*first)
            b = (right, front, .027+(abs(right)-3)*first)
            c = (right, back, .027+(abs(right)-3)*last)
            d = (left, back, .027+(abs(left)-3)*last)
            m.face("#997052", a, b, c)
            m.face("#997052", a, c, d)
        m.face(TEAL, (side*9, front, .027+6*first), (side*9.39, front, .027+6*first),
               (side*9.39, back, .027+6*last), (side*9, back, .027+6*last))
    m.box(TEAL, (side*9.176, 6, .807), (.37, 6, .119))


def floor(m):
    m.box("#959E92", (0, 7.3, -.019), (18.8, 14.36, .072))
    if not m.near:
        return
    for side in (-1, 1):
        walkway(m, side)
        m.beam(OAK, (3*side, 6, -.02), (9*side, 6, .82), 5.998, .094)
        m.box(TEAL, (side*2.7, 7.3, .021), (.12, 14.36, .008))
        m.box(IRON, (side*2.48, 7.3, .023), (.16, 14.36, .008))
        if m.fine:
            for i in range(18):
                y = 3.13+.335*i
                m.beam("#77583E", (3*side, y, .03), (9*side, y, .87), .012, .009)
            for i in range(39):
                m.box(ZINC, (side*2.48, .26+.36*i, .03), (.14, .118, .009))


def hall(m):
    floor(m)
    roof(m)
    m.block("rear", BONE, (0, 14.5, 2.8), (19.2, .24, 5.6))
    m.block("lintel", TEAL, (0, .114, 4.785), (19.2, .228, 1.63))
    m.solid("roof", (0, 7.3, 5.73), (19.4, 15.4, .26))
    for side in (-1, 1):
        x = side*9.48
        m.block(f"wall{side}", BONE, (x, 7.3, 2.8), (.24, 14.35, 5.6))
        m.block(f"door{side}", BONE, (side*6.4, .12, 1.985), (6.4, .24, 3.97))
        m.box(SEA, (side*4.89, -.069, 1.972), (3.26, .13, 3.944))
        m.box(TEAL, (side*8.01, -.046, .657), (3.02, .113, 1.314))
        m.box(GLASS, (side*8.01, -.041, 2.652), (2.59, .122, 1.87))
        m.box(GLASS, (x, 7.3, 4.286), (.266, 13.85, 1.885))
        if not m.near:
            continue
        m.panel(quay, (side*8.025, -.005, 2.623), 3.11, 2.61, tiles=(1, 1))
        m.panel(quay, (side*9.609, 7.3, 1.665), 14.1, 3.324, (0, 0, side*90), (4.4, 1.28))
        m.box(TEAL, (side*9.34, 7.3, .79), (.09, 14.27, 1.58))
        m.box(BRASS, (side*3.274, -.151, 2), (.09, .125, 3.98))
        m.box(ZINC, (side*8.01, -.129, 2.651), (2.62, .094, .063))
        for z in (.45, 3.52):
            m.box(TEAL, (side*4.89, -.151, z), (3.23, .046, .151))
        m.beam(TEAL, (side*3.4, -.151, .46), (side*6.4, -.151, 3.52), .052, .148)
        for y in (.46, 3.1, 5.74, 8.38, 11.02, 13.66):
            m.box(TEAL, (x, y, 2.78), (.364, .18, 5.56))
            if m.fine:
                m.beam(TEAL, (side*9.31, y, 3.811), (side*7.61, y, 5.36), .12)
        for i in range(3):
            m.box(BONE, (side*8.01+(i-1)*.706, -.119, 2.651), (.069, .077, 1.86))
        if m.fine:
            for i in range(11):
                m.box(TEAL, (3.53*side+.284*i*side, -.146, 1.992), (.038, .034, 3.89))
    if m.near:
        m.panel(quay, (0, 14.628, 1.662), 19.18, 3.32, (0, 0, 180), (5.8, 1.28))
        m.box(TEAL, (0, 14.661, 4.37), (19.125, .118, 2.179))
        m.panel(paint.auction, (0, 14.728, 4.37), 6.2, 1.55, (0, 0, 180))
        m.box(IRON, (0, -.223, 4.015), (13.47, .28, .172))
        m.box(TEAL, (0, 14.311, .845), (18.85, .153, 1.69))
        m.box(BRASS, (0, 14.291, 1.688), (18.78, .193, .071))


def bench(m):
    """Four seats share a steel frame. The feet extend into the raked floor."""
    m.solid("seats", (0, 0, .431), (4.36, .592, .862))
    if not m.near:
        m.box(OAK, (0, 0, .41), (4.36, .53, .113))
        m.box(TEAL, (0, .215, .74), (4.36, .095, .316))
        return
    m.box(IRON, (0, .033, .327), (4.218, .181, .093))
    for x in (-1.956, 0, 1.956):
        m.box(TEAL, (x, .04, .166), (.102, .164, .446))
        m.box(TEAL, (x, .228, .593), (.087, .08, .557))
        m.box(IRON, (x, .059, .019), (.169, .422, .113), .008)
    for i in range(4):
        x = (i-1.5)*1.09
        seat = m.box(OAK, (x, -.014, .427), (1.053, .514, .091), .016)
        if m.fine:
            m.top(seat, boards)
            m.box(BRASS, (x, .247, .729), (.228, .031, .081))
        m.box(SEA, (x, .192, .722), (1.055, .074, .289), .014)


def board(m):
    m.board(paint.lot, 4.08, 1.627)


def scales(m):
    """A red needle points to 28 kg, the lot listed on the board behind it."""
    m.block("base", TEAL, (0, 0, .281), (1.82, 1.28, .562), .049)
    m.block("pillar", IRON, (0, .478, 1.114), (.238, .24, 1.109))
    m.solid("head", (0, .376, 1.845), (1, .282, 1))
    m.box(ZINC, (0, -.112, .676), (1.71, 1.077, .105), .023)
    m.disc(TEAL, (0, .385, 1.845), .53, .235, "+y", 32)
    m.disc(BRASS, (0, .248, 1.845), .481, .053, "+y", 32)
    m.panel(paint.dial, (0, .218, 1.845), .897, .897, circle=True)
    if m.near:
        for x in (-.6, .6):
            m.disc(IRON, (x, 0, .593), .101, .119, sides=12)
        m.box(INK, (0, -.631, .335), (1.55, .058, .266))
        m.box(BRASS, (0, -.672, .335), (.66, .037, .145))
    if m.fine:
        for i in range(9):
            m.box(TEAL, (-.276+i*.069, -.695, .335), (.028, .016, .082))


def catch(m):
    """Blue ice crate with cod, ice and silvery tail fins."""
    m.solid("crate", (0, 0, .166), (1.288, .849, .332))
    m.box("#255E74", (0, 0, .136), (1.253, .816, .272), .017)
    if not m.near:
        m.box(BONE, (0, 0, .29), (1.15, .723, .04))
        return
    for side in (-1, 1):
        m.box(TEAL, (0, .405*side, .286), (1.285, .05, .095))
        m.box(TEAL, (.626*side, 0, .286), (.055, .85, .095))
        m.box(INK, (0, .425*side, .186), (.405, .034, .065))
    m.box("#D3E5DF", (0, 0, .272), (1.177, .741, .056))
    for j in range(3):
        y, s = (j-1)*.224, 1 if j == 1 else -1
        fish(m, (.067*s, y, .371), FRESH, 1.141, 90*s)
        if m.fine:
            m.box(BONE, (-.485*s, y+.042, .324), (.07, .065, .072), .006, (0, 8, 31))
