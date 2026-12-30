"""193–206. Fine leather, strapped heels and sculpted evening shoes."""

import numpy as np

from footwear import ACCENT, GOLD, MAIN, METAL, SHADE, THREAD
from footwear.docklauf_parts.trim import belt, rivet
from footwear.elegance_parts.heels import carved, fan, needle, oval
from footwear.elegance_parts.panels import apron, cabochon, counter, sash
from footwear.salon_parts.finish import broaden, smooth_upper
from footwear.summer_parts.straps import buckle, stud
from footwear.summer_parts.uppers import toe
from footwear.track_parts.trim import vents

from .tailoring import bars, derby, monk, pump, rosette, shield


def ink(s):
    u = derby(s, 8, 17, 24, 117, 0.97)
    bars(s, 5, 11)
    u.cap(SHADE, 222, 19, thread=ACCENT)
    u.seam(ACCENT, [(14, 6), (28, 12), (78, 42), (105, 65), (113, 87)])
    broaden(s, -0.14)


def ledger(s):
    u = derby(s, 11, 20, 10, 124)
    monk(u, 154, 35, -17)
    u.counter(ACCENT, [(10, 9, 89), (28, 22, 89), (63, 53, 89), (112, 82, 89)])
    shield(u, MAIN, 216, 19, 2, 8)
    broaden(s, 0.22)


def brief(s):
    pump(s, 33, 6, 174, -37, 27, ACCENT)
    carved(s, (0, 50, 22, 18), (0.45, 44, 18, 19), (0.9, 44, 25, 30), power=0.5)
    strap = sash(s, 137, 16, 15, ACCENT)
    buckle(s, strap, 0.43, 0.14, 20, METAL)


def compass(s):
    u = derby(s, 7, 14, 15, 121, 0.98)
    bars(s, 3, 16, 12)
    for side in (-1, 1):
        for z in (188, 198):
            s.tube(ACCENT, [u.arch(z + a * 0.58, side * a, 1) for a in range(0, 90, 6)], 1.5)
    vents(s, 215, 3, 5, 1.7)


def brass(s):
    u = derby(s, 10, 13, 3, 133)
    belt(u, 162, 28, ACCENT)
    for x in (-17, 17):
        ring = [u.arch(162 + 9 * np.sin(t), x + 12 * np.cos(t), 6) for t in np.linspace(0, 2*np.pi, 17)]
        s.tube(GOLD, ring, 2.4)
    s.tube(GOLD, [u.arch(162, a, 8) for a in range(-9, 10, 3)], 3)
    u.seam(THREAD, [(156, 44), (205, 43), (233, 32), (248, 0)], 2.4)


def graphite(s):
    u = derby(s, 12, 16, 17, 118, 1.015)
    for z in (141, 174):
        monk(u, z, 17, 10, METAL)
    u.cap(SHADE, 226, 43, thread=None)
    broaden(s, 0.35)


def folio(s):
    u = derby(s, 9, 24, 13, 115)
    bars(s, 4, 14, 16, SHADE, True)
    u.panel(ACCENT, [(16, 2, 47), (45, 10, 46), (89, 15, 39), (120, 21, 28)])
    shield(u, ACCENT, 214, 49, 3, -9)
    for a in range(-30, 31, 10):
        rivet(s, lambda h: u.arch(237, a, h), 2, GOLD, 3.5)


def orchid(s):
    pump(s, 68, 18, 189, 43, 8)
    needle(s, 9, 6, ACCENT)
    rosette(s, toe(s, 0.25, 203, 0.74), 8, 21)


def pearls(s):
    pump(s, 49, 10, 193, -22, 16, SHADE)
    carved(s, (0, 39, 19, 13), (0.4, 55, 9, 9), (0.85, 46, 16, 22), role=ACCENT)
    for i in range(-3, 4):
        t = i * 0.16
        cabochon(s, toe(s, t, 207 - 65*t*t, 0.74), (t, 1, 0.35), 7 - abs(i))


def velvet(s):
    u = derby(s, 8, 11, 8, 139, 0.97)
    u.seam(ACCENT, [(24, 27), (81, 64), (130, 48), (177, 42), (222, 33), (233, 0)], 2.8)
    for a in (-18, 0, 18):
        rivet(s, lambda h: u.arch(165 + abs(a), a, h), 6, GOLD)


def lantern(s):
    s.open = True
    s.sole(9, 74, 0.99, 5, rim=SHADE, style="custom")
    fan(s)
    counter(s, 48, 116, 87)
    apron(s, lambda t: 178 - 50*t*t + 24*t, lambda t: 231 + 13*t*t)
    strap = sash(s, 130, 12, -24, ACCENT)
    stud(s, strap, 0.46, GOLD, 5)


def waltz(s):
    pump(s, 55, 4, 208, 0, 12, ACCENT)
    carved(s, (0, 55, 17, 19), (0.5, 53, 12, 14), (0.83, 45, 21, 23), power=0.6)
    for bias in (37, -37):
        sash(s, 147, 11, bias, MAIN if bias > 0 else ACCENT)


def comet(s):
    pump(s, 77, 29, 182, -62, 33)
    needle(s, -6, 4, GOLD)
    for i in range(3):
        path = [toe(s, t, 207 + i*9 - 60*t, 0.74) + [0, 1, 0] for t in np.linspace(-0.2, 0.7, 17)]
        s.tube(ACCENT, path, 2.4, 6)


def midnight(s):
    pump(s, 81, 15, 198, 12, 3, ACCENT)
    oval(s)
    for z in (128, 155):
        strap = sash(s, z, 9, 9, ACCENT)
        stud(s, strap, 0.35, GOLD, 4)


CUTS = dict(enumerate((ink, ledger, brief, compass, brass, graphite, folio,
                       orchid, pearls, velvet, lantern, waltz, comet, midnight), 193))


def build(s, cut):
    CUTS[cut](s)
    if not s.open:
        smooth_upper(s)
