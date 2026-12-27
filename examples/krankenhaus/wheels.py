"""Caster forks, mobile chassis and five-star bases shared by the clinical equipment."""

from math import cos, sin, tau


def caster(m, x, y, radius, brake=False):
    r = radius
    if m.lod:
        m.box("rubber", (x, y, r), (r, 1.65 * r, 2 * r))
        return
    m.disc("rubber", (x, y, r), r, r * .78, 10, 0)
    m.disc("steel", (x, y, r), r * .63, r * .91, 8, 0)
    m.disc("marine", (x, y, r), r * .27, r * 1.04, 8, 0)
    m.box("zinc", (x, y + r * .65, r * 1.83), (.86 * r, .84 * r, r * 1.35), -.30)
    if brake:
        m.box("coral", (x, y - .96 * r, r * 1.97), (r * .80, 1.03 * r, .33 * r), .17)


def chassis(m, width, length, radius, colour="steel"):
    """Four caster wheels joined by a pair of solid transverse beams."""
    r = radius
    for s in (-1, 1):
        m.box(colour, (0, s * length / 2, 2.61 * r), (width + r, 2.15 * r, 1.11 * r))
        for t in (-1, 1):
            caster(m, t * width / 2, s * length / 2, r, s < 0)


def star(m, span, wheel):
    if m.lod == 2:
        m.box("gunmetal", (0, 0, .0575), (span * 1.65, span * 1.65, .115))
        return
    for i in range(5):
        a = tau * i / 5
        x, y = span * sin(a), span * cos(a)
        m.beam("steel", (0, 0, wheel * 3.8), (x, y, wheel * 2.46), .042, .032)
        if m.lod:
            m.box("rubber", (x, y, wheel), (.038, .054, 2 * wheel))
        else:
            caster(m, x, y, wheel)
