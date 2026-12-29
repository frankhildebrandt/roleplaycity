"""Mould a pull-on deck boot and fasten a leather apron over a welder's instep."""

from math import cos

import numpy as np

from footwear import ACCENT, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.trim import buckle, facing, tab
from footwear.track_parts.sleeve import Sleeve
from footwear.track_parts.soles import lugs, sole
from footwear.track_parts.upper import Upper


def deck(s):
    """Sink the quarters into a rubber galosh and fold two pull loops over the dipped rim."""
    sole(s, 19, 4, 1.06, 3, [(0, 5), (8, 0), (83, 0), (115, 3), (149, 0)], rubber=GUM, rim=LIGHT, belt=ACCENT)
    u = Upper(s, 107, 124, 45)
    shaft = Sleeve(s, [(123, 6), (145, 7), (166, 9), (195, 11), (218, 12), (230, 13)],
                   lambda a: 12 * cos(a)**2)
    u.panel(SHADE, [(4, 10, 89), (12, 14, 89), (29, 27, 89), (55, 39, 89),
                    (97, 63, 89), (143, 72, 89), (186, 69, 89), (222, 48, 89)])
    u.cap(SHADE, 232, 46, thread=None)
    shaft.band(ACCENT, (208, -1), (212, 2), (226, 2), (230, 0))
    shaft.band(LIGHT, (200, 1), (204, 1))
    for angle in (0, 180):
        shaft.panel(SHADE, [(h, angle - 12, angle + 12) for h in shaft.levels], lift=2.8)
        tab(shaft, angle)
    for angle in (90, -90):
        insert = [(124, 6), (134, 17), (145, 28), (166, 33), (180, 24), (195, 13), (207, 9)]
        shaft.panel(ACCENT, [(y, angle - span, angle + span) for y, span in insert], columns=9, lift=2.6)
    s.box(SHADE, (1, 46, 1), (44, 9, 15))


def shield(s, u, shaft):
    """Bridge the bend between shaft and vamp with a single curved protective flap."""
    rows = []
    for z, width in ((190, 21), (179, 36), (158, 41), (139, 43), (124, 44)):
        rows.append([u.arch(z, a, 5) for a in np.linspace(-width, width, 11)])
    for y, left, right in ((133, -48, 50), (149, -45, 59), (161, -43, 62),
                           (170, -41, 65), (181, -38, 63), (188, -34, 48)):
        rows.append([shaft.at(y, a, 7.5) for a in np.linspace(left, right, 11)])
    flap = np.array(rows)
    t = np.linspace(0, np.pi / 2, len(rows))[:, None]
    facing(s, ACCENT, flap, -13 * np.stack((np.zeros_like(t), np.cos(t), np.sin(t)), axis=2))
    border = np.vstack((flap[::-1, 0], flap[0, 1:-1], flap[:, -1]))
    s.tube(THREAD, border, 1.45, 5)
    for side in (-1, 1):
        rivet = np.array([u.arch(173 + 4*np.sin(a), side*26 + 5*np.cos(a), 6)
                          for a in np.arange(8) * np.pi/4])
        s.loft(METAL, [rivet - [0, 3, 0], rivet])


def welder(s):
    """Cut deep grooves between raked tread blocks and buckle the apron at the ankle."""
    sole(s, 28, 8, 1.095, 8, [(0, 9), (69, 9), (100, 17), (119, 17), (143, 9)],
         rim=SHADE, belt=GUM)
    lugs(s, (19, 43, 67, 144, 168, 192, 216, 240, 260), 19, 11, rake=6)
    u = Upper(s, 119, 124, 52)
    shaft = Sleeve(s, [(133, 5), (149, 7), (170, 9), (187, 10), (200, 8)], lambda a: 9 * cos(a))
    shaft.band(LINING, (179, 0), (185, 5), (193, 5), (200, 0))
    u.cap(SOLE, 205, 31)
    u.panel(SHADE, [(5, 6, 90), (13, 1, 90), (38, 18, 90), (70, 39, 90), (117, 78, 90)])
    u.seam(THREAD, [(15, 11), (38, 25), (70, 46), (107, 78), (112, 90)])
    shield(s, u, shaft)
    buckle(shaft, 163, role=MAIN)
