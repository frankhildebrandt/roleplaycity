"""Teak sun lounger with a raised back. The head end faces +Y."""

from math import cos, degrees, sin

import numpy as np

from terrace import cushion, timber

RECLINE = .463
TOP = .42


def recline(part, hinge):
    """Turn a flat rail around the hinge of the back."""
    c, s = cos(RECLINE), sin(RECLINE)
    for points, pivot in ((part.positions, np.array(hinge)), (part.normals, np.zeros(3))):
        y, z = (points - pivot)[:, 1:].T
        points[:, 1:] = np.column_stack((c*y - s*z, s*y + c*z)) + pivot[1:]


def lounger(m):
    """Long legs reach into the sand, so the frame stands level on the sloping terrace."""
    m.solid("Couch", (0, 0, TOP/2), (.7, 2, TOP))
    m.solid("Head", (0, .72, .515), (.68, .55, .19))
    for y in (-.645, .045):
        cushion(m, (0, y, TOP-.055), (.325, .342, .055))
    cushion(m, (0, .693, .502), (.325, .315, .062), back=True, tilt=degrees(RECLINE))
    for side in (-1, 1):
        timber(m, (side*.325, 0, .27), (.046, 1.98, .075))
        for y in (-.84, .8):
            timber(m, (side*.325, y, .075), (.056, .066, .42))
        if m.near:
            recline(timber(m, (side*.27, .7, .33), (.04, .66, .05)), (0, .4, .33))
    for y in (-.967, .967):
        timber(m, (0, y, .27), (.604, .046, .075))
    if not m.near:
        return
    for i in range(9 if m.fine else 4):
        timber(m, (0, -.9+i*1.28/(8 if m.fine else 3), .297), (.604, .086, .018))
    for i in range(4 if m.fine else 2):
        recline(timber(m, (0, .49+i*.17*(1 if m.fine else 3), .358), (.5, .086, .016)), (0, .4, .33))
    for side in (-1, 1):
        timber(m, (side*.2, .88, .4), (.036, .046, .26))
