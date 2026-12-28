"""Sandblasted opal pendant and a double-ended bath with a floor-standing mixer."""

import numpy as np

from examples.glow import lamp
from finishes import ASH, BRASS, FOAM, GOLD, INK, MILK, SLATE, WHITE


def pendant(m):
    """Origin at the ceiling. Keep even the bottom diffuser above standing headroom."""
    m.disc(INK, (0, 0, -.024), .104, .048, sides=18)
    m.disc(BRASS, (0, 0, -.208), .014, .322, sides=8)
    m.disc(INK, (0, 0, -.37), .066, .112, sides=12)
    m.lathe(ASH, (0, 0, -.541), [(.083, .158), (.256, .112), (.34, .051), (.336, .025),
                               (.247, .069), (.092, .114)], 26)
    m.oval(lamp(MILK), (0, 0, -.527), (.231, .231, .147), sides=18)
    if m.near:
        m.disc(INK, (0, 0, -.554), .288, .028, sides=26)
        m.disc(GOLD, (0, 0, -.584), .265, .032, sides=26)
    if m.fine:
        m.disc(BRASS, (0, 0, -.648), .185, .015, sides=24)


def bath(m):
    m.solid("basin", (0, 0, .318), (1.84, .92, .636))
    m.solid("tap", (0, .53, .46), (.202, .136, .92))
    m.box(SLATE, (0, 0, .049), (1.11, .428, .098), .027)
    profile = [(.0, .098), (.332, .098), (.377, .123), (.411, .253),
               (.46, .601), (.454, .635), (.421, .641), (.405, .609),
               (.342, .282), (.307, .22), (.26, .197), (0, .197)]
    basin = m.lathe(WHITE, (0, 0, 0), profile, sides=36)
    basin.positions[:, 0] *= 2
    basin.normals[:, 0] /= 2
    basin.normals[:] /= np.linalg.norm(basin.normals, axis=1, keepdims=True)
    m.rail(BRASS, [(0, .53, .046), (0, .53, .907), (0, .241, .907), (0, .241, .832)],
           .027, .057, sides=10)
    if m.near:
        m.disc(INK, (0, .53, .025), .069, .05, sides=14)
        m.disc(SLATE, (0, -.05, .201), .048, .008, sides=18)
        m.disc(BRASS, (0, .53, .746), .036, .258, "+x", 12)
    if m.fine:
        for side in (-1, 1):
            m.disc(FOAM, (side*.132, .53, .746), .04, .023, "+x", 10)
        m.box(ASH, (.509, 0, .66), (.227, .854, .038), .012)
        for i in range(2):
            x = .504+i*.038
            m.disc(MILK, (x, .135-i*.276, .744+i*.031), .051, .13+i*.062, sides=14)
            m.disc(INK, (x, .135-i*.276, .814+i*.062), .004, .012, sides=6)
