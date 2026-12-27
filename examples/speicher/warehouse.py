"""Brick piers, steel lights and a converted loading entrance under three warehouse roofs."""

from math import cos, pi, sin

import greenware as gw

from examples.cladding import open_box
from finishes import BRASS, DARK, GLASS, GOLD, INK, IRON, JADE, LIGHT, NUT, PAPER, STEEL, TIDE, WAX, brick, oak
from plan import BACK, FRONT, HALF, HEIGHT

OUTER, REAR = HALF+.36, BACK+.36


def masonry(m, points, rear=False):
    """Keep the mortar courses aligned across all the separate piers, heads and gables."""
    vertices = [(x, REAR if rear else -FRONT, z) for x, z in points]
    uv = [(x/1.76, -z/1.76) for x, z in points]
    triangles = [(0, i+1, i) if rear else (0, i, i+1) for i in range(1, len(points)-1)]
    m.put(brick, gw.mesh(vertices, triangles, uv0=uv))


def facade(m):
    """Use one tiled running bond on each outer face. The vestibule and windows are open."""
    def piece(a, b, low=0, high=HEIGHT):
        x, z = (a+b)/2, (low+high)/2
        w, h = b-a, high-low
        size, at = (w, 2*FRONT, h), (x, 0, z)
        m.solid(f"bay_{len(m.boxes)}", at, size)
        hidden = ["-y"]
        if low in (0, 2.75):
            hidden.append("-z")
        if high == HEIGHT or m.near:
            hidden.append("+z")
        if a == 1.2:
            hidden.append("-x")
        if b == -1.2:
            hidden.append("+x")
        m.put(PAPER, open_box(size, *hidden, at=at))
        masonry(m, [(a, low), (b, low), (b, high), (a, high)])

    def trim(colour, at, size):
        m.put(colour, open_box(size, "+y", "-z", at=at))

    x = -HALF
    for a, b in ((-11.71, -8.29), (-7.12, -3.72), (-2.77, -1.72), (-1.2, 1.2),
                 (1.72, 2.77), (3.53, 5.57), (6.6, 8.7), (9.7, 11.8)):
        piece(x, a)
        if a == -1.2:
            piece(a, b, 2.75)
        else:
            sill = 2.27 if a > 6 else .91
            piece(a, b, 0, sill)
            piece(a, b, 3.24)
            window(m, (a+b)/2, b-a, sill)
        x = b
    piece(x, HALF)
    m.box(BRASS, (0, 0, .007), (2.4, .36, .014))
    for sign in (-1, 1):
        m.box(IRON, (sign*1.298, -.026, 1.375), (.196, .49, 2.75))
        m.box(BRASS, (sign*1.302, -.282, 1.369), (.04, .022, 2.738))
    m.box(IRON, (0, -.024, 2.817), (2.89, .532, .134))
    for x in (-12.38, -7.7, -3.22, 3.19, 6.09, 9.2, 12.38):
        trim(DARK, (x, -.257, 2.08), (.375, .154, 4.16))
        if m.near:
            m.box(LIGHT, (x, -.351, 2.091), (.209, .034, 3.782))
            trim(IRON, (x, -.28, .225), (.46, .22, .45))
            m.box(WAX, (x, -.281, 3.813), (.487, .23, .144))
    if m.near:
        m.put(DARK, open_box((2*OUTER, .12, .204), "+y", at=(0, -.24, 4.05)))
        m.put(WAX, open_box((2*OUTER+.12, .244, .119), "+y", at=(0, -.302, 4.184)))
        for sign in (-1, 1):
            trim(IRON, (sign*7.04, -.218, .156), (11.26, .076, .312))
            m.disc(IRON, (sign*11.99, -.303, 2.09), .078, 4.18, sides=12)
            for z in (.52, 2.88):
                m.disc(BRASS, (sign*11.99, -.303, z), .092, .074, sides=12)


def window(m, x, w, low):
    h = 3.24-low
    for side in (-1, 1):
        m.box(INK, (x+side*(w/2-.055), 0, low+h/2), (.11, .259, h))
    for z in (low+.045, 3.195):
        m.box(IRON, (x, 0, z), (w-.22, .25, .09))
    if m.near:
        m.box(WAX, (x, -.083, low-.051), (w+.17, .541, .102))
        m.box(DARK, (x, -.221, 3.338), (w+.216, .082, .196))
        panes = max(2, round(w/.69))
        for i in range(1, panes):
            m.box(IRON, (x+w*(i/panes-.5), 0, low+h/2), (.053, .131, h-.18))
        if low < 2:
            m.box(IRON, (x, -.01, 2.672), (w-.22, .166, .058))
        if m.fine:
            for i in range(2*panes+1):
                m.box(LIGHT, (x+w*(i/(2*panes)-.5), -.275, 3.34), (.099, .026, .18))


def envelope(m):
    m.panel(oak, (0, (FRONT+BACK)/2, .012), 2*HALF, BACK-FRONT, (-90, 0, 0), (6.8, 12.4))
    span = REAR+FRONT
    for sign in (-1, 1):
        x = (HALF+OUTER)/2*sign
        at, size = (x, (REAR-FRONT)/2, HEIGHT/2), (.36, span, HEIGHT)
        m.solid(f"flank_{sign}", at, size)
        m.put(DARK, open_box(size, "-x", "+x", "-y", "+z", "-z", at=at))
        a, b = sorted((HALF*sign, OUTER*sign))
        masonry(m, [(a, 0), (b, 0), (b, HEIGHT), (a, HEIGHT)])
        for u, turn in ((HALF, -90), (OUTER, 90)):
            m.panel(brick, (sign*u, at[1], HEIGHT/2), span, HEIGHT,
                    (0, 0, turn*sign), (span/1.76, HEIGHT/1.76))
        if m.near:
            for y in (.16, 5.5, 10.97, 16.4, 21.3):
                hidden = "-x" if sign > 0 else "+x"
                m.put(DARK, open_box((.12, .34, 4.1), hidden, "-z", at=(sign*(OUTER+.06), y, 2.05)))
            for z in (.27, 3.75):
                m.box(IRON, (sign*(OUTER+.04), at[1], z), (.08, span, .19))
    at, size = (0, (BACK+REAR)/2, HEIGHT/2), (2*HALF, .36, HEIGHT)
    m.solid("rear", at, size)
    m.panel(brick, (0, BACK, HEIGHT/2), 2*HALF, HEIGHT, tiles=(2*HALF/1.76, HEIGHT/1.76))
    masonry(m, [(-HALF, 0), (HALF, 0), (HALF, HEIGHT), (-HALF, HEIGHT)], rear=True)
    at, size = (0, (REAR-FRONT)/2, HEIGHT+.11), (2*OUTER, span, .22)
    m.solid("roof", at, size)
    m.box(IRON, at, size)
    if m.near:
        for y in (1.19, 4.64, 7.68, 11.9, 15.55, 19.68):
            m.put(NUT, open_box((2*HALF, .21, .19), "+z", "-x", "+x", at=(0, y, HEIGHT-.095)))


def roof(m):
    """Three separate ridges, two round loft windows and the surviving goods hoist."""
    bay = OUTER/3
    for centre in (-2*bay, 0, 2*bay):
        rise = 2.88 if not centre else 2.11
        gable = [(centre-bay, 4.32), (centre+bay, 4.32), (centre, 4.32+rise)]
        masonry(m, gable)
        masonry(m, gable, rear=True)
        profile = [(-bay, 0), (0, rise), (bay, 0), (bay, .16), (0, rise+.16), (-bay, .16)]
        m.put(IRON, gw.loft([profile], 22.35, axis="-y", at=(centre, 21.89, 4.32)))
        if m.near:
            m.put(TIDE, gw.loft([profile], .09, axis="-y", at=(centre, -.46, 4.32)))
            m.box(STEEL, (centre, 10.695, 4.32+rise+.196), (.177, 22.48, .091))
            if m.fine:
                for i in range(-8, 9):
                    if i:
                        x = i*.475
                        m.box(STEEL, (centre+x, 10.72, 4.486+rise*(1-abs(x)/bay)), (.031, 22.3, .054))
        if centre:
            for r, y, colour in ((.63, -.222, DARK), (.54, -.304, WAX), (.444, -.386, GLASS)):
                m.disc(colour, (centre, y, 5.145), r, .084, "+y", 32)
            if m.near:
                m.box(INK, (centre, -.456, 5.145), (.062, .06, .912))
                m.box(INK, (centre, -.466, 5.145), (.912, .082, .062))
    m.box(INK, (0, -.226, 5.231), (2.403, .092, 1.758))
    for sign in (-1, 1):
        x = sign*.572
        m.box(TIDE, (x, -.313, 5.233), (1.108, .082, 1.612))
        if m.near:
            m.box(JADE, (x, -.389, 5.233), (.093, .07, 1.813), turn=(0, 35*sign, 0))
            for z in (4.516, 5.95):
                m.put(IRON, open_box((1.083, .074, .089), "+y", at=(x, -.391, z)))
    m.box(NUT, (0, -.929, 6.37), (.236, 1.498, .218))
    m.disc(IRON, (0, -1.5, 6.09), .218, .12, "+x", 24)
    if m.near:
        m.disc(GOLD, (0, -1.5, 6.09), .078, .16, "+x", 16)
        m.rail(IRON, [(0, -1.48, 5.99), (0, -1.48, 5.51)], .029)
        m.rail(BRASS, [(.129*cos(pi*i/10), -1.48, 5.38+.129*sin(pi*i/10)) for i in range(5, 22)], .032)


def warehouse(m):
    envelope(m)
    facade(m)
    roof(m)
