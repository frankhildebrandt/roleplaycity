"""Joinery in dark oak with glazed flutes and brass rails. Table linen and candlelight."""

from examples.glow import lamp
from palette import (BRASS, BUTTER, COFFEE, CREAM, GOLD, HONEY, INK, LINEN, MOSS,
                     OAK, PINE, RED, WINE, checks)


def counter(m):
    m.solid("counter", (0, 0, .54), (4.56, .94, 1.08))
    m.box(COFFEE, (0, 0, .108), (4.434, .786, .216))
    m.box(PINE, (0, 0, .571), (4.456, .82, .852))
    m.box(HONEY, (0, 0, 1.032), (4.56, .94, .096), .025)
    if m.near:
        for i in range(43):
            m.box(MOSS, ((i-21)*.102, -.426, .553), (.081, .042, .736), .007)
        for h in (.18, .921):
            m.box(OAK, (0, -.439, h), (4.487, .05, .079))
            m.box(BRASS, (0, -.468, h), (4.492, .011, .018))
        m.disc(BRASS, (0, -.542, .188), .026, 4.437, "+x", 12)
        for i in range(-2, 3):
            m.disc(BRASS, (i*.991, -.472, .188), .02, .145, "+y", 8)
            m.box(GOLD, (i*.991, -.453, .56), (.048, .014, .66))


def runner(m):
    cloth = m.box(CREAM, (0, 0, .002), (.548, 1.078, .004))
    m.top(cloth, checks)
    if not m.near:
        return
    for side in (-1, 1):
        m.panel(checks, (0, side*.539, -.112), .548, .224,
                (0, 0, 180 if side > 0 else 0), (1, .41))
        if m.fine:
            m.box(WINE, (0, side*.539, -.229), (.549, .006, .012))


def candle(m):
    if m.fine:
        m.lathe(BRASS, (0, 0, 0), [(.055, 0), (.064, .008), (.061, .016), (.048, .024)], sides=24)
        m.lathe(LINEN, (0, 0, 0), [(.042, .019), (.042, .172), (.04, .182),
                                    (.025, .181), (.013, .174)], sides=24)
        m.lathe(lamp(BUTTER), (0, 0, 0), [(.007, .184), (.016, .195), (.014, .216),
                                         (.002, .248)], sides=12)
    else:
        m.disc(BRASS, (0, 0, .012), .064, .024, sides=16)
        m.disc(LINEN, (0, 0, .10), .042, .163, sides=16)
        m.oval(lamp(BUTTER), (0, 0, .213), (.016, .016, .035), sides=8)
    if m.near:
        m.disc(INK, (0, 0, .184), .003, .026, sides=6)
        for h in (.034, .068):
            m.disc(RED, (0, 0, h), .044, .017, sides=24 if m.fine else 16)


def bottle(m):
    m.lathe(PINE, (0, 0, 0), [(.049, 0), (.057, .013), (.057, .212), (.053, .235),
                              (.026, .257), (.02, .27), (.02, .351)], sides=16)
    m.disc(WINE, (0, 0, .339), .023, .061, sides=16)
    if m.near:
        m.disc(CREAM, (0, 0, .121), .059, .101, sides=18)
        m.disc(BRASS, (0, 0, .317), .024, .012, sides=16)
        m.disc(WINE, (0, -.057, .12), .032, .007, "+y", 12)
        if m.fine:
            m.disc(GOLD, (0, -.061, .12), .012, .006, "+y", 8)
