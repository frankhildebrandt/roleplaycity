"""The delivery apron and open-air garden use their own continuous surfaces."""

from math import cos, pi, sin

from examples.baudi.hof.belag import Deck, slab
from examples.baudi.hof.druck import CREAM, DARK, GOLD, PETROL
from examples.baudi.hof.plakate import daisy


def service():
    p = Deck(-45, -50, 17, 81, 24)
    p.rect("#788383", -45, -50, -28, -29)
    for x in range(-44, -27, 4):
        p.line("#647072", .045, (x, -50), (x, -29))
    for z in range(-49, -28, 4):
        p.line("#647072", .045, (-45, z), (-28, z))
    for x in (-44.12, -28.88):
        for z in range(-34, 30, 2):
            p.line(GOLD, .14, (x-.32, z), (x+.32, z+1.23))
        p.line(CREAM, .13, (x, -34.42), (x, 30.92))
    for z in range(-17, 30, 5):
        p.line(CREAM, .135, (-37, z), (-37, z+2.35))
    for z in (-18, 0, 18):
        p.arrow(-40.52, z, pi, 1.33)
        p.arrow(-33.52, z, 0, 1.33)
    p.label(-33.49, 25.13, "ANLIEFERUNG", 1.27, CREAM, 6.47)
    p.label(-35.33, -24.21, "TOR 01", 1.48, CREAM, 4.65)
    for r in (6.59, 12.41):
        approach = [(-28-r+4*(1-3*t*t+2*t*t*t), -17.5-14*t) for t in (i/32 for i in range(32))]
        arc = [(-28-r*cos(i*pi/64), -31.5-r*sin(i*pi/64)) for i in range(33)]
        p.line(GOLD, .14, *approach, *arc)
    p.arrow(-31.33, -40.10, pi*.39, 1.05)
    for z in (-44, -38):
        p.line(CREAM, .16, (-31.49, z), (-28.08, z))
    return p.finish()


def lieferweg(m):
    slab(m, service, 17, 81, [(s*7.09, z) for s in (-1, 1) for z in (-35, -18, 3, 21, 39)])


def garden():
    p = Deck(28, -32, 17, 31, 64)
    p.paving(28, -32, 45, -1, .6, .3)
    for s in (-1, 1):
        for width, offset, paint in ((.17, 0, PETROL), (.055, .19, GOLD)):
            z = -12+s*(1.9+offset)
            x = 36.5+s*(1.5+offset)
            for a, b in ((28, 34.78), (38.22, 44.87)):
                p.line(paint, width, (a, z), (b, z))
            for a, b in ((-31.86, -14.1), (-9.9, -1.14)):
                p.line(paint, width, (x, a), (x, b))
    for radius, colour in ((1.38, DARK), (1.26, CREAM), (1.21, PETROL)):
        p.d.ellipse((p.point(36.5-radius, -12-radius), p.point(36.5+radius, -12+radius)), fill=colour)
    daisy(p.d, *p.point(36.5, -12), .92*p.scale, GOLD)
    return p.finish(asphalt=False)


def gartenboden(m):
    slab(m, garden, 17, 31, [(s*6.65, z) for s in (-1, 1) for z in (-12, 4.5, 12)])
