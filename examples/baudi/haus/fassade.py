"""Raised tool silhouettes and ruler graduations on the two long shopfront fascias."""

import greenware as gw

from bau import brace


def relief(m, x, paint, outline):
    """The outlines are defined clockwise from the view of a pedestrian."""
    vertices = [(x+u, v+1) for u, v in reversed(outline)]
    m.add(paint, gw.loft([vertices], .139, axis="-y"))


def rule(m):
    for s in (-1, 1):
        m.box("gold", (s*2.35, -.039, 1), (2.064, .078, .059))
        if m.lod == 2:
            continue
        for i in range(-4, 5):
            h = .217 if i % 4 == 0 else .085
            m.box("gold", (s*2.35+i*.21, -.034, 1+h/2), (.033, .063, h))


def werkzeug(m):
    """Hammer, saw and screwdriver."""
    rule(m)
    brace(m, "gold", (-5.237, .322), (-4.365, 1.557), -.072, .138, .249)
    relief(m, -4.69, "white", [(-.558, .662), (-.318, .867), (.093, .844), (.869, .32),
                               (.628, -.026), (.168, .301), (.052, .484), (-.188, .634)])
    relief(m, 0, "white", [(-.882, -.578), (.304, .648), (.741, .236), (.551, .091),
                           (.526, .195), (.331, -.035), (.304, .066), (.1, -.154),
                           (.077, -.052), (-.126, -.256), (-.144, -.143), (-.351, -.358),
                           (-.37, -.252)])
    brace(m, "gold", (.115, 1.647), (.81, 1.009), -.158, .157, .24)
    brace(m, "white", (4.064, .364), (5.169, 1.486), -.061, .113, .102)
    brace(m, "gold", (4.636, .935), (5.323, 1.65), -.118, .249, .324)
    if not m.lod:
        brace(m, "white", (4.087, .382), (4.209, .502), -.072, .145, .179)
        brace(m, "honey", (4.75, 1.057), (5.236, 1.572), -.245, .03, .065)


def gartenbild(m):
    """Roller, plant pot and ruled set square."""
    rule(m)
    m.slab("white", (-4.69, -.071, 1.543), (1.33, .408, .157), .095, turn=(90, 0, 0))
    m.box("gold", (-4.69, -.078, .493), (.179, .162, .697))
    for a, b in (((-4.69, .819), (-4.69, 1.012)), ((-4.69, 1.012), (-3.903, 1.222)),
                 ((-3.903, 1.222), (-3.903, 1.55)), ((-3.903, 1.55), (-4.079, 1.55))):
        brace(m, "white", a, b, -.057, .108, .077)
    relief(m, 0, "gold", [(-.512, -.124), (.512, -.124), (.372, -.783), (-.372, -.783)])
    m.box("gold", (0, -.076, .919), (1.184, .163, .114))
    m.box("white", (0, -.069, 1.22), (.081, .101, .559))
    relief(m, 0, "white", [(.041, .356), (.24, .668), (.692, .771), (.614, .372),
                            (.386, .173), (.041, .151)])
    relief(m, 0, "white", [(-.044, .079), (-.487, .142), (-.718, .513), (-.332, .521), (-.044, .317)])
    m.box("white", (4.115, -.067, .961), (.245, .13, 1.473))
    m.box("white", (4.71, -.081, .297), (1.441, .168, .244))
    brace(m, "gold", (4.088, 1.642), (5.353, .313), -.132, .154, .183)
    if not m.lod:
        for i in range(1, 8):
            m.box("navy", (4.072, -.141, .351+i*.159), (.132 if i % 2 else .079, .032, .027))
