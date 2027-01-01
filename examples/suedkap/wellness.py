"""Whirlpool, sauna and fire bowl of the villa."""

from math import cos, pi, sin, sqrt, tau

from examples.finish import ThinGlass
from examples.glow import Glow, lamp

from colours import ALU, CHARCOAL, CORTEN, CREAM, SOOT, SPOT, SPRUCE, STONE, TEAK, TEAKLIGHT, WHITE
from prints import teak, water

GLASS = ThinGlass((.12, .14, .15, 1-sqrt(.8)), .1)


def whirlpool(m):
    """Six people fit into the square tub behind upright boards. The water shines from below."""
    w, h = 2.3, .86
    m.box(CHARCOAL, (0, 0, .04), (w-.12, w-.12, .08))
    for i in range(4):
        m.box(TEAK, ((w/2-.03)*cos(i*pi/2), (w/2-.03)*sin(i*pi/2), .46), (.05, w-.02, .76), 0, (0, 0, 90*i))
        m.panel(teak, ((w/2)*sin(i*pi/2), -(w/2)*cos(i*pi/2), .46), w-.02, .76, (0, 0, 90*i), (2, 1))
    for i in range(4):
        a = i*pi/2
        m.box(WHITE, ((w/2-.14)*cos(a), (w/2-.14)*sin(a), h), (.3, w+.04, .09), .035, (0, 0, 90*i))
    m.panel(Glow(water, 1.4), (0, 0, h-.07), w-.5, w-.5, (-90, 0, 0), (2, 2))
    if m.near:
        for i in range(4):
            a = i*pi/2+pi/4
            m.box("#2C6C74", (1.02*cos(a)*1.2, 1.02*sin(a)*1.2, h+.05), (.34, .16, .05), .022, (0, 0, 45+90*i+90))
        m.box(TEAKLIGHT, (0, -w/2-.19, .2), (.9, .32, .05), .006)
        m.box(TEAK, (0, -w/2-.19, .1), (.84, .28, .16))
        for i in range(10 if m.fine else 0):
            a = tau*i/10
            m.disc(WHITE, (.5*cos(a), .5*sin(a), h-.066), .055+.02*sin(i*2), .006, sides=10)
    m.solid("tub", (0, 0, .46), (w, w, .92))


def sauna(m):
    """A spruce cabin with a bench, a back rest and a stove, 2.4 metres wide and 2 metres deep. The glass door stands open."""
    w, d, h = 2.4, 2, 2.2
    for name, at, size in (("back", (0, d/2-.04, h/2), (w, .08, h)), ("left", (-w/2+.04, 0, h/2), (.08, d, h)),
                           ("right", (w/2-.04, 0, h/2), (.08, d, h)), ("roof", (0, 0, h-.04), (w, d, .08))):
        m.box(SPRUCE, at, size, .004)
        m.solid(name, at, size)
    m.box(SPRUCE, (0, 0, .006), (w, d, .012), .002)
    for side in (-1, 1):
        m.panel(teak, (side*(w/2-.081), 0, h/2), d-.1, h-.16, (0, 0, -90*side), (1, 3))
        m.panel(teak, (side*(w/2+.001), 0, h/2), d, h, (0, 0, 90*side), (1, 3))
    m.panel(teak, (0, d/2-.081, h/2), w-.16, h-.16, None, (2, 3))
    for name, z, y, depth in (("bench", .45, .3, .5), ("tier", .9, .74, .36)):
        for i in range(5 if m.fine else 1):
            size = depth/5-.012 if m.fine else depth
            at = y-depth/2+(i+.5)*depth/5 if m.fine else y
            m.box("#E5C593", (0, at, z), (2.22, size, .035), .004)
        m.box(SPRUCE, (0, y+depth/2-.04, z/2), (2.22, .04, z))
        m.solid(name, (0, y, z/2), (2.22, depth, z+.03))
    m.box(Glow("#FFC98A", 2), (0, .91, .8), (2.1, .012, .03))
    # The stove stands beside the door with a cage of dark stones.
    m.box(SOOT, (-.9, -.68, .31), (.38, .38, .6), .01)
    m.solid("stove", (-.9, -.68, .35), (.4, .4, .7))
    for i in range(14 if m.fine else 4):
        m.oval("#5F5B56", (-.9+.13*cos(i*2.4)*(i % 3)/2, -.68+.13*sin(i*2.4)*(i % 3)/2, .63+.018*(i % 4)), (.07, .06, .05), (20*i, 11*i, 0), 7)
    left, right, front = -.5, .48, -d/2+.02
    for x in (-w/2+.06, left, right, w/2-.06):
        m.box(ALU, (x, front, h/2), (.035, .035, h-.12))
    m.box(ALU, (0, front, h-.1), (w-.1, .035, .04))
    for a, b in ((-w/2+.08, left), (right, w/2-.08)):
        m.panel(GLASS, ((a+b)/2, front, h/2), b-a, h-.2)
        m.solid("pane", ((a+b)/2, front, h/2), (b-a, .04, h))
    # The sliding leaf rests in front of the right pane.
    m.panel(GLASS, (.8, front-.03, h/2-.02), .76, h-.26)
    m.box(TEAK, (.5, front-.05, 1.05), (.035, .03, .5), .008)
    if m.near:
        m.lathe(TEAKLIGHT, (.98, -.72, .012), [(0, 0), (.1, 0), (.12, .2), (.11, .2), (.095, .02)], 16)
        m.box(CREAM, (.8, .74, .93), (.4, .28, .04), .014)
        m.disc(SPOT, (0, -.3, h-.085), .05, .01, sides=14)


def brazier(m):
    """A weathered steel bowl on a stone ring. The flames of the camp fire burn inside."""
    m.lathe(STONE, (0, 0, 0), [(0, 0), (.52, 0), (.52, .12), (.48, .14), (0, .14)], 36)
    m.lathe(CORTEN, (0, 0, .14), [(0, 0), (.24, 0), (.5, .22), (.53, .27), (.49, .27), (.24, .06), (0, .05)], 36)
    m.disc(lamp("#D8481A"), (0, 0, .205), .22, .02, sides=18)
    m.solid("bowl", (0, 0, .2), (1.06, 1.06, .41))
