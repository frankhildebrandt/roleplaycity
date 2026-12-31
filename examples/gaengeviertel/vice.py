"""Swivelling bench vice clamping a copper elbow between replaceable pipe jaws."""

from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_circle, profile_rounded_rect, rounded_path

from examples.tontechnik.finishes import front
from surfaces import BRASS, COPPER, IRON, PETROL, STEEL, TAR, ZINC
from tool_atlas import SIZE, hardware, strip

X, Y = -1.05, -.154


def swivel(m):
    """Step the cast foot inwards above the mounting bolts."""
    if not m.fine:
        m.disc(IRON, (X, Y, 1.001), .238, .09, sides=28)
        return
    m.lathe(IRON, (X, Y, .956), [(.238, 0), (.238, .028), (.231, .034),
                                (.181, .034), (.181, .071), (.165, .096)], 24)
    m.disc(STEEL, (X, Y, 1.006), .186, .009, sides=24)
    for i in range(6):
        a = tau*i/6
        m.disc(ZINC, (X+.205*cos(a), Y+.205*sin(a), 1.001), .021, .022, sides=6)


def jaw(m, side):
    """Use a flared casting and a hardened diamond-cut face tangent to the copper."""
    y = Y+side*.182
    if not m.fine:
        m.box(PETROL, (X, y, 1.303), (.474, .154, .169))
        m.box(ZINC, (X, Y+side*.169, 1.404), (.486, .184, .046))
        return
    sections = [(.163, 1.193), (.165, 1.263), (.205, 1.323), (.237, 1.342), (.237, 1.393)]
    outlines = [profile_rounded_rect(2*r, .154, .024, corner_steps=2) for r, _ in sections]
    m.put(PETROL, gw.loft(outlines, path=[(X, y, z) for _, z in sections], crease_deg=43))
    plate = m.box(STEEL, (X, y, 1.405), (.486, .157, .044), .006)
    m.top(plate, hardware)
    strip(m.parts[-1][1], 310-side*26, 310+side*26)
    cap = m.box(ZINC, (X, Y+side*.091, 1.395), (.477, .028, .064), .004)
    front(m, cap, hardware, rear=side < 0)
    strip(m.parts[-1][1], 344, 371)
    for offset in (-.162, .162):
        m.disc(IRON, (X+offset, Y+side*.077, 1.395), .011, .003, "+y", 8)


def spindle(m):
    """Let the polished tommy bar slide through the rounded nose of the lead screw."""
    if m.fine:
        profile = [(.033, 0), (.048, .008), (.054, .021), (.054, .068),
                   (.05, .079), (.036, .088), (.036, .223), (.059, .223), (.059, .252)]
        m.put(STEEL, gw.revolve(profile, sides=16, axis="+y", at=(X, -.6665, 1.148)))
        for z in (.905, 1.39):
            m.oval(IRON, (X, -.621, z), (.032, .032, .031), sides=10)
        m.disc(BRASS, (X, -.577, 1.148), .045, .012, "+y", 16)
    else:
        m.disc(STEEL, (X, -.503, 1.148), .045, .327, "+y", 20)
    m.disc(ZINC, (X, -.621, 1.148), .019, .493, sides=12)


def elbow(m):
    """Seat the copper bend inside a turned brass sleeve with a recessed opening."""
    path = [(X, Y, 1.254), (X, Y, 1.612), (-.628 if m.fine else -.55, Y, 1.612)]
    if m.fine:
        bend = rounded_path(path, .164, steps=7)
        pipe = m.put(hardware, gw.sweep(profile_circle(.077, sides=16), bend, crease_deg=80))
        pipe.uv0[:] = (pipe.uv0[:, ::-1]*[138, 19]+[243, 378])/SIZE
        sleeve = [(.078, 0), (.097, .008), (.097, .066), (.091, .08),
                  (.09, .092), (.066, .092), (.062, .086), (.062, 0)]
        m.put(BRASS, gw.revolve(sleeve, sides=16, axis="+x", at=(-.642, Y, 1.612)))
        m.disc(TAR, (-.627, Y, 1.612), .063, .004, "+x", 16)
    else:
        m.rail(COPPER, path, .077, .164, sides=16)
        if m.near:
            m.disc(BRASS, (-.598, Y, 1.612), .097, .082, "+x", 16)
            m.disc(TAR, (-.548, Y, 1.612), .054, .008, "+x", 16)


def vice(m):
    swivel(m)
    m.box(PETROL, (X, -.158, 1.152), (.361, .552, .213), .027)
    spindle(m)
    for side in (-1, 1):
        jaw(m, side)
    elbow(m)
