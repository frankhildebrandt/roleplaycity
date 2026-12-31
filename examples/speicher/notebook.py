"""Portable studio workstation. The tilted screen still fits the original desk envelope."""

from dataclasses import replace
from math import cos, radians, sin

import greenware as gw
import numpy as np

from examples.glow import screen
from examples.restaurant.model import take_face
from examples.studio_props import BLACK, BRASS, IRON, NICKEL, RUBBER, Shell, strip

TILT = 6
SINE, COSINE = sin(radians(TILT)), cos(radians(TILT))
BEAD = ("#8d999d", .34, .82)
KEYS = (40, 41, 382, 161)


def palm(xy):
    return (211, 132) + xy*(900, -900)


def ports(side, run):
    """The two sides use the port strip. The front and rear share an unbroken bead."""
    u = 424 if side % 2 else 445
    v = 256 + (run-run[-1]/2)*1080
    return np.array([(x, y) for x in (u, u+12) for y in v])


def keyboard(m):
    """Raise six shallow rows out of one continuous well. Key gaps live in the height map."""
    left, top, right, bottom = KEYS
    rows = [(bottom, .024)]
    for v in range(bottom, top, -20):
        rows.extend([(v-2, .026), (v-18, .026), (v-20, .024)])
    uv = np.array([(x, y) for y, _ in rows for x in (left, left+3, right-3, right)])
    xy = (uv - (211, 132))/(900, -900)
    z = [h if i in (1, 2) else .024 for _, h in rows for i in range(4)]
    faces = np.vstack([np.array(strip(3))+i*4 for i in range(len(rows)-1)])
    m.put(None, gw.mesh(np.column_stack((xy, z)), faces, uv0=uv, crease_deg=38))


def base(m):
    shell = Shell(m, (.435, .284), .014)
    if m.fine:
        shell.walls([(0, .011, None), (.003, .009, RUBBER), (.009, 0, IRON),
                     (.02, 0, ports), (.022, .0005, NICKEL), (.024, .003, BEAD)])
        left, top, right, bottom = KEYS
        shell.cap(.024, .003, palm, window=((right-left)/900, (bottom-top)/900),
                  offset=(0, (132-(top+bottom)/2)/900))
        keyboard(m)
    else:
        shell.walls([(0, 0, None), (.024, 0, IRON)])
        shell.cap(.024, 0, palm)


def lid(m, booking):
    """The outer bead sets both the 284 mm crown and the 146.5 mm rear limit."""
    half = (.130-.004*SINE)/COSINE
    if m.fine:
        profile = [(-.006, .004, None), (-.004, 0, BEAD), (.003, 0, IRON),
                   (.004, 0, NICKEL), (.006, .0025, BLACK)]
    else:
        profile = [(-.004, 0, None), (.004, 0, IRON)]
    y = .1465 - max((half-inset)*SINE-z*COSINE for z, inset, _ in profile)
    shell = Shell(m, (.435, half*2), .013, at=(0, y, .154), turn=(90-TILT, 0, 0))
    shell.walls(profile)
    rear, front = profile[0], profile[-1]
    shell.cap(*rear[:2], lambda xy: (211, 388)+xy*(-894, -894), bottom=True)
    shell.cap(*front[:2], BLACK, window=(.402, .226))
    m.panel(screen(booking), (0, y-front[0]*COSINE, .154+front[0]*SINE),
            .402, .226, turn=(-TILT, 0, 0))
    if m.fine:
        barrel = m.disc(IRON, (0, .116, .024), .009, .356, "+x", 12)
        for side in (-1, 1):
            take_face(barrel, 0, side)
            sleeve = m.disc(BEAD, (side*.154, .116, .024), .011, .056, "+x", 12)
            cap = take_face(sleeve, 0, side)
            m.parts.append((BRASS, replace(sleeve, indices=cap)))
        lens = (0, y+.120*SINE-.007*COSINE, .154+.120*COSINE+.007*SINE)
        m.put(IRON, gw.cylinder(.0037, .002, axis="+y", at=lens, turn=(-TILT, 0, 0), sides=10))
