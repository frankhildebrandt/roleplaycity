"""Hydraulic tattoo chair with a split back, a head pad and separate forearm rests."""

from math import cos, radians, sin

import greenware as gw
from greenware.geom import profile_rounded_rect

from finishes import BRASS, GOLD, HARBOUR, INK, LEAF, PAPER, STEEL


def cushion(m, colour, at, size, radius, turn=None):
    """Loft a shallow crown around a rounded back or seat pad."""
    w, h, depth = size
    profile = profile_rounded_rect(w, h, radius, corner_steps=(4, 2, 1)[m.lod])
    contours = [profile*.94, profile, profile*.86] if m.fine else [profile]
    m.put(colour, gw.loft(contours, depth, axis="-y" if turn else "+z", at=at, turn=turn, crease_deg=56))


def base(m):
    m.disc(INK, (0, 0, .034), .381, .068, sides=32)
    m.disc(STEEL, (0, 0, .203), .092, .27, sides=16)
    if m.near:
        m.disc(BRASS, (0, 0, .073), .358, .019, sides=32)
        m.lathe(INK, (0, 0, .082), [(.351, 0), (.293, .036), (.133, .052), (.127, .155)])
        m.disc(BRASS, (0, 0, .227), .133, .023)
    if m.fine:
        m.rail(STEEL, [(-.115, .055, .19), (-.115, .394, .103),
                       (.115, .394, .103), (.115, .055, .19)], .016, .034)
        m.disc(INK, (0, .394, .103), .029, .146, "+x", 12)


def spine(m, leather, piping):
    """Tilt the upholstered panels and their central support around the same hinge."""
    angle, turn = radians(12), (-12, 0, 0)

    def point(dx, depth, height):
        return dx, .288+depth*cos(angle)+height*sin(angle), .44-depth*sin(angle)+height*cos(angle)

    m.box(STEEL, point(0, .055, .46), (.083, .064, .984), .01, turn)
    pads = ((.179, .604, .321), (.53, .58, .347), (.874, .332, .216))
    for height, width, size in pads:
        cushion(m, INK, point(0, .066, height), (width, size, .079), .08, turn)
        cushion(m, leather, point(0, -.012, height), (width-.012, size-.013, .085), .073, turn)
        if m.fine:
            for side in (-1, 1):
                m.rail(piping, [point(side*(width/2-.068), -.097, height+dy)
                                for dy in (-size*.27, size*.27)], .005, sides=6)
    if m.near:
        for x in (-.117, .117):
            m.disc(BRASS, point(x, .054, .766), .015, .212, sides=10)


def chair(m, design):
    """Local +Z after export faces the footrest. Seat top at 46 cm, pelvis 6 cm forward."""
    dock = design == HARBOUR
    leather, piping = ("#293841", GOLD) if dock else (LEAF, PAPER)
    m.solid("seat", (0, .039, .433), (.883, .795, .866))
    m.solid("back", (0, .394, 1.06), (.574, .304, .646))
    m.solid("foot", (0, -.563, .079), (.561, .467, .158))
    base(m)
    m.box(INK, (0, -.014, .343), (.624, .584, .076), .028)
    cushion(m, leather, (0, -.04, .374), (.648, .576, .086), .082)
    spine(m, leather, piping)
    m.box(INK, (0, -.595, .016), (.544, .365, .032), .011)
    for side in (-1, 1):
        m.rail(STEEL, [(side*.25, -.235, .329), (side*.25, -.383, .053),
                       (side*.25, -.743, .035)], .02, .041)
        x = side*.383
        m.disc(STEEL, (x, .044, .538), .028, .374, sides=12)
        m.box(INK, (x, -.014, .373), (.145, .259, .114), .023)
        cushion(m, leather, (x, -.037, .722), (.149, .486, .063), .055)
        if m.near:
            m.box(BRASS, (x, -.039, .715), (.148, .46, .018), .006)
            m.disc(BRASS, (x, .044, .508), .044, .085, sides=10)
        if m.fine:
            m.disc(STEEL, (x+side*.074, -.013, .376), .039, .021, "+x", 10)
            m.disc(GOLD, (x+side*.096, -.013, .376), .021, .023, "+x", 10)
    if m.fine:
        for i in range(-4, 5):
            m.box(STEEL, (0, -.595+i*.035, .034), (.448, .009, .004))
