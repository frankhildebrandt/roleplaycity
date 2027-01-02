"""Bar stool of Saltlight in the colours of the club: a linen cushion on teak, brass and night blue."""

from math import cos, sin, tau

from examples.finish import Finish

LINEN, TEAK, NIGHT, BRASS = "#e4dac7", "#a97d52", "#16283a", "#9a7a45"
FINISHES = {BRASS: Finish(.34, metal=.68), TEAK: Finish(.58), NIGHT: Finish(.5)}


def ring(count, radius, z):
    return [(radius*cos(tau*i/count), radius*sin(tau*i/count), z) for i in range(count)]


def hoop(m, colour, radius, z, thickness):
    points = ring(m.sides(32), radius, z)
    m.rail(colour, points + points[:1], thickness)


def stool(m):
    """The cushion ends 47 cm above the floor and takes the same room as the pub's stool."""
    m.solid("Seat", (0, 0, .235), (.409, .409, .47))
    if not m.near:
        for colour, z, radius, length in ((NIGHT, .015, .2, .03), (BRASS, .2, .03, .34), (TEAK, .385, .215, .03),
                                          (LINEN, .435, .232, .07)):
            m.disc(colour, (0, 0, z), radius, length)
        return
    m.lathe(NIGHT, (0, 0, 0), [(0, 0), (.205, 0), (.205, .012), (.19, .02), (.05, .034), (0, .034)], 32)
    m.lathe(BRASS, (0, 0, .03), [(0, 0), (.027, 0), (.027, .3), (.075, .34), (0, .34)], 16)
    m.lathe(TEAK, (0, 0, .366), [(0, 0), (.19, 0), (.222, .016), (.222, .034), (0, .034)], 32)
    m.lathe(LINEN, (0, 0, .4), [(0, 0), (.226, 0), (.235, .018), (.235, .04), (.222, .06), (.19, .07), (0, .07)], 32)
    hoop(m, BRASS, .168, .15, .0095)
    for x, y, z in ring(3, .168, .15):
        m.rail(BRASS, [(.1*x, .1*y, z), (x, y, z)], .007, sides=6)
    if m.fine:
        hoop(m, NIGHT, .2305, .4, .0055)
