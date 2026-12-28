"""Timber and steel Warren trusses, a roof with real openings and four pitched roof lights."""

import greenware as gw

from examples.glow import lamp
from bau import brace, wall

ROOF_THICKNESS = .224
LIGHT_WIDTH = 3
LIGHT_LENGTH = 27.6


def binder(m):
    """The lower flange rests at 5.8 m. Bolt plates cover each meeting of two webs."""
    m.box("navy", (0, 0, .099), (55.24, .268, .198))
    m.box("ash", (0, 0, 1.702), (55.24, .27, .244))
    for i in range(-8, 8):
        a, b = (.179, 1.643) if i % 2 == 0 else (1.643, .179)
        brace(m, "ash", (3.432*i, a), (3.432*(i+1), b), 0, .165, .165)
    if m.lod == 2:
        return
    for z, paint in ((.194, "petrol"), (1.594, "oak")):
        m.box(paint, (0, 0, z), (55.215, .315, .049))
    for i in range(-8, 9):
        x, z = 3.432*i, .224 if i % 2 == 0 else 1.595
        m.box("petrol", (x, 0, z), (.35, .304, .281))
        if m.lod == 0:
            m.box("steel", (x, 0, z), (.176, .326, .074))
            if i % 2 == 0:
                m.box("navy", (x, 0, .903), (.074, .089, 1.481))
    if m.lod == 0:
        m.box("gold", (0, 0, .047), (55.09, .282, .042))


def dach(m):
    """The five roof plates leave four 3 m slots for the raised lanterns."""
    for x0, x1 in ((-28, -22.5), (-19.5, -8.5), (-5.5, 5.5), (8.5, 19.5), (22.5, 28)):
        wall(m, f"platte_{x0}", x0, x1, 0, 33.16, 0, ROOF_THICKNESS)
    for start, end in ((0, 2.75), (2.75+LIGHT_LENGTH, 33.16)):
        for x in (-21, -7, 7, 21):
            wall(m, f"steg_{x}_{start}", x-LIGHT_WIDTH/2, x+LIGHT_WIDTH/2, start, end, 0, ROOF_THICKNESS)
    for s in (-1, 1):
        m.box("navy", (s*27.957, 16.56, .219), (.176, 33.384, .356))
    for y in (.026, 33.126):
        m.box("navy", (0, y, .224), (55.88, .21, .347))
    if m.lod == 2:
        return
    for y in (.022, 33.13):
        m.box("gold", (0, y, .368), (56.16, .268, .055))
    for s in (-1, 1):
        m.box("gold", (s*27.957, 16.56, .368), (.224, 33.265, .055))
    for x in range(-26, 27, 2):
        if abs(abs(x)-7) < 1.5 or abs(abs(x)-21) < 1.5:
            continue
        m.box("stone", (x, 16.573, .226), (.048, 33.049, .072))
        if not m.lod:
            m.box("silver", (x, 16.583, -.037), (.107, 32.326, .102))


def oberlicht(m):
    """Fit the reveals inside the clear opening. Only the raised caps lap onto the roof."""
    m.solid("glas", (0, 0, .617), (2.99, 27.59, .112))
    m.box("navy", (0, 0, .965), (.159, 27.748, .171))
    inner, edge = 1.49-.163/2, LIGHT_WIDTH/2
    for s in (-1, 1):
        m.box("slate", (s*(inner+edge)/2, 0, ROOF_THICKNESS/2), (edge-inner, LIGHT_LENGTH, ROOF_THICKNESS))
        m.box("slate", (s*1.49, 0, (.452+ROOF_THICKNESS)/2), (.163, 27.782, .452-ROOF_THICKNESS))
        brace(m, "ice", (s*.034, .93), (s*.389, .799), 0, 27.56, .055)
        brace(m, "foam", (s*.978, .582), (s*1.503, .391), 0, 27.56, .052)
    shoulder = .969 - (.969-.423)*inner/edge
    face = [(-inner, .012), (inner, .012), (inner, shoulder), (0, .969), (-inner, shoulder)]
    for y in (-13.72, 13.8):
        m.add("mist", gw.loft([face], .08, axis="-y"), (0, y, 0))
    count = (14, 7, 2)[m.lod]
    for i in range(count+1):
        y = 27.56*(i/count-.5)
        for s in (-1, 1):
            brace(m, "petrol", (0, .97), (s*1.478, .41), y, .107, .135)
        if not m.lod:
            m.box("white", (0, y, .172), (3.048, .104, .12))


def lichtband(m):
    m.box("slate", (0, 0, .123), (5.2, .37, .16))
    m.box(lamp("white"), (0, 0, .034), (5.04, .328, .068))
    if m.lod == 2:
        return
    for s in (-1, 1):
        m.box("gold", (s*2.568, 0, .119), (.08, .388, .199))
        m.box("steel", (s*2.143, 0, .367), (.032, .044, .344))
        if m.lod == 0:
            m.box("mist", (0, s*.104, .015), (4.997, .016, .043))
            m.box("graphite", (s*2.145, 0, .51), (.14, .154, .065))
