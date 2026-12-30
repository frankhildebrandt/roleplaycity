"""Brass and enamel lights. Ceiling hooks and wall mounts are part of each fitting."""

from math import cos, sin, tau

from examples.glow import lamp
from model import BLUE, BRASS, CREAM, GOLD, INK, NAVY, RED, WHITE


def pendant(m):
    m.disc(INK, (0, 0, .572), .014, .612, sides=8)
    m.disc(NAVY, (0, 0, .859), .098, .042)
    m.disc(BRASS, (0, 0, .323), .072, .107, "detail")
    m.lathe(RED, (0, 0, 0), [(.312, .118), (.282, .161), (.172, .202), (.119, .276),
                            (.073, .299)], "detail", sides=24)
    m.disc(RED, (0, 0, .18), .285, .127, "far", sides=8)
    m.disc(lamp(CREAM), (0, 0, .123), .304, .023, "detail", sides=24)
    m.disc(GOLD, (0, 0, .143), .319, .026, "fine", sides=24)
    m.lathe(lamp(WHITE), (0, 0, 0), [(.047, 0), (.1, .024), (.125, .07), (.124, .127)],
            "detail", sides=16)
    for i in range(8):
        a = i * tau / 8
        m.disc(BRASS, (.093 * cos(a), .093 * sin(a), .283), .009, .032, "fine", sides=5)


def lantern(m):
    m.eased(NAVY, (0, -.031, .44), (.176, .062, .36), .013)
    m.tube(BLUE, [(0, 0, .472), (0, -.183, .607), (0, -.353, .607), (0, -.353, .443)],
           .027, "detail", bend=.061, sides=10)
    m.box(BLUE, (0, -.175, .507), (.057, .347, .053), "far")
    m.disc(BRASS, (0, -.353, .417), .053, .16, sides=10)
    m.lathe(lamp(CREAM), (0, -.353, 0), [(.094, .05), (.112, .092), (.112, .34)], "fine", sides=20)
    m.disc(lamp(CREAM), (0, -.353, .19), .112, .31, "plain", sides=8)
    shade = [(.201, .339), (.17, .36), (.061, .428)]
    m.lathe(NAVY, (0, -.353, 0), shade, "fine", sides=24)
    m.lathe(NAVY, (0, -.353, 0), shade, "plain", sides=10)
    m.disc(BRASS, (0, -.353, .342), .204, .021, "fine", sides=24)
    m.lathe(BLUE, (0, -.353, 0), [(.102, 0), (.141, .038), (.141, .072)], "fine", sides=20)
    m.disc(BLUE, (0, -.353, .036), .141, .072, "plain", sides=10)
    for i in range(6):
        a = i * tau / 6
        m.disc(NAVY, (.123 * cos(a), -.353 + .123 * sin(a), .204), .01, .301, "fine", sides=5)
