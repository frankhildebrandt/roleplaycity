"""Stepped lime parapet and a loft with standing-seam roofing and a brass porthole."""

from math import cos, pi, sin

import greenware as gw

from finishes import BLUE, BONE, BRASS, GOLD, INK, LEAF, PAPER, PINE, SAGE, STEEL


def porthole(m, z):
    for radius, depth, y, colour in ((.607, .124, -.063, INK), (.55, .096, -.155, BRASS),
                                     (.473, .04, -.216, BLUE), (.421, .023, -.247, STEEL)):
        m.disc(colour, (0, y, z), radius, depth, "+y", 48)
    if not m.near:
        return
    m.box(BLUE, (0, -.267, z), (.065, .034, .88))
    m.box(BLUE, (0, -.272, z), (.88, .036, .064))
    if m.fine:
        for i in range(12):
            a = i*pi/6
            m.disc(GOLD, (.51*cos(a), -.209, z+.51*sin(a)), .018, .028, "+y", 8)


def dock_roof(m, design):
    width, rise = design.half+.3, 2.28
    m.put(BLUE, gw.loft([[(-width, 0), (width, 0), (0, rise)]], 10.4, axis="-y", at=(0, 10.4, 3.68)))
    porthole(m, 4.65)
    if m.fine:
        for i in range(-24, 25):
            x = i*.22
            h = rise*(1-abs(x)/width)-.053
            m.box(design.accent, (x, -.021, 3.68+h/2), (.031, .033, h))

    def pitched(finish, y, depth, extra, offset, thickness):
        """Extrude a continuous ridge so the sloping boards meet without doubled end faces."""
        x = width + extra
        z = 3.68 + rise + offset - thickness/2
        foot = z - rise*x/width
        contour = [(-x, foot), (0, z), (x, foot), (x, foot+thickness),
                   (0, z+thickness), (-x, foot+thickness)]
        m.put(finish, gw.loft([contour], depth, axis="-y", at=(0, y+depth/2, 0)))

    pitched(INK, 5.2, 11.24, .22, .11, .204)
    pitched(PAPER, -.523, .206, .25, .008, .241)
    if m.near:
        pitched(BRASS, -.637, .022, .23, -.025, .053)
        pitched(BLUE, 10.879, .118, .245, .018, .242)
        for side in (-1, 1):
            m.box(INK, (side*(width+.219), 5.2, 3.572), (.148, 10.97, .148))
    if m.fine:
        for i in range(18):
            pitched(BLUE, .02+.611*i, .049, .164, .228, .071)
    m.box(INK, (0, 5.2, 6.126), (.49, 11.36, .209))
    if m.near:
        m.box(GOLD, (0, -.655, 5.954), (.241, .045, .241), turn=(0, 45, 0))


def garden_roof(m, design):
    width = 2*design.half+.6
    m.box(PINE, (0, 5.2, 3.777), (width+.52, 10.99, .194))
    m.box(SAGE, (0, 5.2, 3.918), (width+.31, 10.74, .088))
    m.box(LEAF, (0, 5.2, 4.008), (width+.1, 10.5, .092))
    for i, span in enumerate((7.74, 6.94, 5.96)):
        h = 4.054+.178*i
        m.box(design.plaster, (0, .192, h+.089), (span, .54, .178))
        if m.near:
            m.box(BRASS if i == 2 else PINE, (0, -.094, h+.148), (span+.086, .032, .044))
    if m.near:
        m.box(GOLD, (0, -.307, 3.747), (width+.475, .024, .036))
        for side in (-1, 1):
            x = side*4.52
            m.box(BONE, (x, .142, 4.148), (.494, .486, .188))
            m.oval(PAPER, (x, .142, 4.284), (.159, .159, .159), sides=16)
    if m.fine:
        for i in range(20):
            m.box(PINE, (0, .64+.493*i, 4.073), (width-.34, .028, .038))
