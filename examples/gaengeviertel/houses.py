"""Three accessible ground floors with independent thresholds, windows and door pockets."""

from floors import floor, panelling
from masonry import Opening, Wall, window
from roofs import chimney, gable, sawtooth
from surfaces import (BEAM, BRASS, CREAM, IRON, MOSS, OAK, PETROL, SAND, SOAP, STEEL, TAR,
                      boards, clinker, limewash, pantiles, quay, setts)


def envelope(m, width, depth, height, render, front, east, back, west, wet, lining, ground=boards):
    side = width/2
    floor(m, ground, side, depth, wet)
    Wall(m, height, y=.15, skin=render, paint=lining).run(-side, side, *front)
    Wall(m, height, y=depth-.15, skin=render, outside=1, paint=lining).run(-side, side, *back)
    for x, direction, openings in ((-side, -1, west), (side, 1, east)):
        Wall(m, height, x=x-direction*.15, skin=render, outside=direction, paint=lining).run(
            .3, depth-.3, *openings)
    m.box(SAND, (0, depth/2, height+.064), (width, depth, .128))
    m.solid("ceiling", (0, depth/2, height+.064), (width, depth, .128))
    if m.near:
        for x in (-side+.1, side-.1):
            m.box(IRON, (x, -.092, height/2), (.089, .1, height))
            for z in (.38, height-.38):
                m.box(BRASS, (x, -.115, z), (.108, .114, .054))


def seilerei(m):
    h = 3.74
    envelope(m, 16.4, 9.8, h, quay,
             [window(-6.48, 1.7), window(-3.64, 1.7), Opening(-.45, 1.94, 0, 2.5),
              window(3.13, 1.68), window(6.32, 1.7)],
             [Opening(3.12, 1.76, 0, 2.4), window(7.98, 1.3, 1.79)],
             [window(-5.65, 2.34, 1.24), window(-.25, 1.2, 1.81),
              window(3.04, 1.48, 1.38), window(6.67, 1.32, 1.81)],
             [window(2.07)], wet=[(-1.75, .95, 6.1), (4.98, 7.9, 6.1)], lining=SAND)
    panelling(m)
    Wall(m, h, x=1.1, paint=PETROL).run(.3, 9.5)
    Wall(m, h, y=5.95, paint=MOSS).run(-7.9, .95, Opening(-3.22), Opening(-1))
    Wall(m, h, x=-1.9, paint=SOAP).run(6.1, 9.5)
    Wall(m, h, y=5.95).run(1.25, 7.9, Opening(3.79), Opening(5.83))
    Wall(m, h, x=4.83, paint=SOAP).run(6.1, 9.5)
    for left, right, rise in ((-8.2, .73, 2.83), (.73, 8.2, 2.31)):
        gable(m, left, right, 0, 9.8, h+.128, rise, quay, BEAM, pantiles, 0, valley=left > 0)
    chimney(m, -5.8, 7.87, h+1.3, 2.24)
    if m.near:
        for x in (-7.68, -5, -2.28, .76):
            m.box(BEAM, (x, 3.05, h-.111), (.155, 5.5, .222))
        for x in (-3.73, 4.45):
            m.box(OAK, (x, -.055, h+1.02), (1.25, .12, 1.52))
            m.box(IRON, (x, -.127, h+1.08), (1.107, .056, 1.253))
            m.box(BEAM, (x, -.625, h+1.88), (.183, 1.325, .176))
            if m.fine:
                m.disc(BRASS, (x, -1.13, h+1.68), .145, .109, "+x")
                m.rail(TAR, [(x, -1, h+1.69), (x, -1.025, h+.83),
                             (x, -1.225, h+.75), (x, -1.25, h+1.66)], .021, .07)


def blechwerk(m):
    h = 4.09
    envelope(m, 11.6, 9, h, clinker,
             [window(-3.67, 2.4, 1.28, 2.83, 4), Opening(1, 2.24, 0, 2.65),
              window(3.92, 2.23, .98, 2.83, 4)],
             [window(2.67, 3.32, 1.66, 3.47, 5), window(6.47, 2.88, 1.66, 3.47, 5)],
             [window(-3.6, 1.6, 1.84), window(1.8, 4.31, 1.68, 3.51, 6)],
             [window(7.17, 1.41, 1.84)], wet=[(-5.5, -1.67, 5.95)], lining=SOAP, ground=setts)
    Wall(m, h, x=-1.52, paint=PETROL).run(.3, 8.7, Opening(3.74))
    Wall(m, h, y=5.8, paint=SAND).run(-5.5, -1.67, Opening(-4.13))
    sawtooth(m, 5.8, 9, h+.128)
    if m.near:
        for y in (1.18, 4.35, 7.79):
            m.box(STEEL, (2.065, y, h-.15), (6.87, .072, .3))
            if m.fine:
                for z in (h-.314, h-.023):
                    m.box(IRON, (2.061, y, z), (6.853, .185, .038))


def wohnhaus(m):
    h = 3.21
    envelope(m, 10.4, 9, h, limewash,
             [window(-2.87, 2.32, .72, 2.49, 3), Opening(.45, 1.84, 0, 2.43),
              window(3.08, 1.67, .92)],
             [window(6.42, 1.78, 1.72)],
             [window(-2.36, 1.84, 1.41), window(2.31, 1.36, 1.72)],
             [window(2.17, 2.34, 1.16), window(6.27, 1.6, .96)], wet=[(.74, 4.9, 4.8)], lining=CREAM)
    Wall(m, h, y=4.65, paint=SOAP).run(-4.9, 4.9, Opening(-.68), Opening(1.82))
    Wall(m, h, x=.59).run(4.8, 8.7)
    gable(m, -5.2, 5.2, 0, 9, h+.128, 3.16, limewash, PETROL)
    chimney(m, -1.46, 5.72, h+2, 1.88)
    if m.near:
        m.box(PETROL, (.45, -.624, 2.76), (2.85, 1.268, .144))
        m.box(CREAM, (.45, -1.27, 2.732), (2.93, .064, .122))
        for x in (-.77, 1.67):
            m.rail(IRON, [(x, -.005, 2.09), (x, -.94, 2.688)], .036)
        for side in (-1, 1):
            m.box(MOSS, (side*.396, -.048, 4.607), (.745, .111, 1.34))
            if m.fine:
                for i in range(7):
                    m.box(PETROL, (side*.396, -.12, 4.087+.176*i), (.686, .045, .117))
