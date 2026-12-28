"""Two-sided roadside pylon, gable medallion and enamel room plaques."""

from functools import partial

import greenware as gw
from greenware.geom import profile_circle

from examples.glow import sign as neon
import art
from examples.cladding import open_box
from palette import BRASS, CORAL, GOLD, INK, LIT, NAVY, PETROL, RUST, SHELL


def badge(m, x, y, z, radius, side=-1):
    face = gw.panel(profile_circle(radius, sides=32), axis="-y" if side < 0 else "+y",
                    at=(x, y, z))
    m.put(art.emblem, face)


def emblem(m):
    m.disk(NAVY, (0, 0, 0), .685, .105, "y", 36)
    m.lathe(BRASS, (0, -.088, 0), [(.65, 0), (.65, .056), (.616, .056), (.616, 0)],
            36, 1, axis="+y")
    badge(m, 0, -.078, 0, .62)
    for x in (-1, 1):
        for i, length in enumerate((.92, .74, .49)):
            m.box(SHELL, ((.77 + length/2)*x, .025, .16-i*.16), (length, .07, .065), .018, 1)


def road_sign(m):
    m.lathe(INK, (0, 0, 0), [(.42, 0), (.42, .16), (.35, .22), (.28, .22),
                               (.24, .61), (.19, .71), (.19, 2.29), (.083, 2.377),
                               (.083, 2.98), (.169, 3.06), (.169, 3.42)], 16)
    m.solid("mast", (0, 0, 1.65), (.58, .58, 3.3))
    for height in (.24, .65, 1.08, 1.92, 2.26):
        m.disk(BRASS, (0, 0, height), .27 if height < .5 else .208, .052, sides=16, last=1)
    m.disk(CORAL, (0, 0, 1.50), .198, .785, sides=16)
    for height in (1.29, 1.69):
        m.disk(SHELL, (0, 0, height), .20, .178, sides=16, last=1)
    m.box(PETROL, (0, 0, 3.88), (3.87, .35, 1.45), .135)
    m.box(GOLD, (0, 0, 3.88), (3.79, .37, 1.36), .116, 1)
    m.box(INK, (0, 0, 3.88), (3.65, .389, 1.215), .08)
    m.solid("kasten", (0, 0, 3.88), (3.87, .38, 1.45))
    m.box(SHELL, (0, 0, 4.93), (3.35, .24, .8), .09)
    m.box(PETROL, (0, 0, 4.93), (3.255, .32, .71), .067)
    m.disk(INK, (0, 0, 5.94), .91, .195, "y", 40)
    m.disk(BRASS, (0, 0, 5.94), .868, .21, "y", 40, 1)
    m.solid("krone", (0, 0, 5.65), (1.7, .23, 2.24))
    arrow = [(-1.47, -.296), (1.14, -.296), (1.14, -.5),
             (1.93, 0), (1.14, .5), (1.14, .296), (-1.47, .296)]
    for color, scale, depth in ((GOLD, 1, .15), (CORAL, .924, .21)):
        points = [(x*scale, z*scale) for x, z in arrow]
        m.put(color, gw.loft([points], depth, axis="-y", at=(0, depth/2, 2.675)))
    m.solid("pfeil", (.23, 0, 2.675), (3.4, .24, .59))
    for side in (-1, 1):
        turn = (0, 0, 0 if side == -1 else 180)
        m.print(neon(art.neon), (0, .215*side, 3.88), 3.46, 1.025, turn)
        m.print(neon(art.wordmark), (0, .195*side, 4.93), 3.03, .585, turn)
        m.print(neon(art.vacancy), (-.147, .14*side, 2.675), 2.21, .414, turn)
        badge(m, 0, .125*side, 5.94, .812, side)
        for x in (-1, 1):
            for i in range(5):
                m.disk(LIT, (x*1.77, .207*side, 3.43+i*.225), .032, .036, "y", 8, 0)
            for i in range(3):
                w = .78 - i*.14
                m.box(CORAL, (x*(.79+w/2), side*.035, 5.92-i*.185), (w, .066, .098), .016, 1)


def entrance(m):
    m.box(CORAL, (0, 0, 0), (2.99, .138, .572), .052)
    m.box(GOLD, (0, -.059, 0), (2.915, .088, .51), .028, 1)
    m.put(NAVY, open_box((2.86, .058, .469), at=(0, -.094, 0), window=(2.8, .452)), last=1)
    m.print(art.reception, (0, -.123, 0), 2.8, .452)
    for x in (-1.18, 1.18):
        m.box(INK, (x, .075, .196), (.062, .128, .325), last=1)
        m.disk(BRASS, (x, -.13, 0), .032, .016, "y", 12, 0)


def room_number(m, index):
    m.box(BRASS, (0, 0, 0), (.445, .046, .272), .017)
    m.print(partial(art.number, index), (0, -.034, 0), .42, .246)
    for x in (-.174, .174):
        m.disk(GOLD, (x, -.033, 0), .009, .022, "y", 8, 1)
        m.box(RUST, (x, -.045, 0), (.012, .002, .0025), last=0)


def coast_print(m):
    m.box(INK, (0, 0, 0), (1.016, .065, 1.27), .01)
    m.put(SHELL, open_box((.956, .014, 1.215), at=(0, -.034, 0), window=(.824, 1.06)))
    m.print(art.poster, (0, -.041, 0), .824, 1.06)
    for s in (-1, 1):
        m.box(BRASS, (s*.475, -.04, 0), (.016, .015, 1.22), last=1)
        m.box(BRASS, (0, -.04, s*.6), (.95, .015, .016), last=1)
