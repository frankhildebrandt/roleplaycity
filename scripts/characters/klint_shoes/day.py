"""221–238. Walking shoes, athletic lasts and protective footwear."""

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.docklauf_parts.trim import belt, heel_loop, rivet
from footwear.docklauf_parts.upper import Upper
from footwear.elegance_parts.heels import carved
from footwear.elegance_parts.panels import sash
from footwear.salon_parts.finish import broaden, smooth_upper, stacked, welt
from footwear.summer_parts.straps import buckle, sling
from footwear.summer_parts.uppers import bind, quarters, toe, vamp
from footwear.track_parts.running import mesh
from footwear.track_parts.soles import lugs, sole, studs
from footwear.track_parts.trim import pull, tie, vents

from .construction import boot, buttons, cuff, fins, trainer, zip_side
from .tailoring import bars, derby, pump, shield


def dune(s):
    stacked(s, 15, 13, 1.01, 7, GUM)
    u, shaft = boot(s, 182, 4, 9, 2, 39)
    lace(shaft, (154, 138), (150, 165), ACCENT)
    u.seam(THREAD, [(11, 40), (45, 37), (93, 19), (113, 9), (133, 34), (149, 77)])
    welt(s, GUM, 2.4)


def hearth(s):
    s.open = True
    s.sole(17, 7, 1.045, 4, rim=GUM, style="wedge")
    front, _ = vamp(s, 96, 142, 0.63, 2.8)
    back = quarters(s, front, [(0, 15), (33, 17), (56, 32), (95, 51)])
    bind(s, np.vstack((back, front[-5:2:-1])), ACCENT, 4)
    for z in (164, 183):
        s.tube(THREAD, ridge(s, z), 2.2)


def ridge(s, z):
    return [toe(s, t, z + 24*abs(t), 0.63) for t in np.linspace(-0.88, 0.88, 17)]


def road(s):
    u = derby(s, 10, 7, 3, 137, 1.015)
    u.seam(ACCENT, [(71, 7), (134, 43), (202, 48), (229, 30), (236, 0)], 2.8)
    belt(u, 156, 13, SHADE)
    for z in range(120, 213, 11):
        u.seam(THREAD, [(z, 40), (z+2, 51)], lift=3)
    broaden(s, 0.25)


def ribbon(s):
    pump(s, 15, 7, 200, -8, 24)
    carved(s, (0, 45, 28, 29), (0.8, 44, 27, 30), power=0.63)
    for z in (137, 168):
        sash(s, z, 17, -19, ACCENT)
    broaden(s, 0.26)


def leaf(s):
    stacked(s, 11, 26, 0.984, 22)
    u, shaft = boot(s, 222, 4, 2, 12, 35)
    for a in (-90, 90):
        shaft.panel(ACCENT, [(130, a-4, a+4), (157, a-29, a+29),
                             (188, a-36, a+36), (218, a-27, a+27)], columns=8)
        for offset in range(-20, 21, 10):
            s.tube(SHADE, [shaft.at(y, a+offset, 2) for y in range(157, 219, 10)], 1.3)
    heel_loop(shaft)
    u.cap(MAIN, 217, 14, thread=SHADE)


def showers(s):
    s.sole(24, 9, 1.045, 2, rim=SHADE, style="wedge")
    u, shaft = boot(s, 307, 10, -5, 3, 49)
    for y in (269, 296):
        cuff(shaft, y, 13, ACCENT, 4)
    u.cap(ACCENT, 216, 47, thread=None)
    u.counter(SHADE, [(10, 19, 89), (32, 20, 83), (56, 70, 88)])
    heel_loop(shaft)


def dawn(s):
    u = trainer(s, 29, 13, 11, 1, 114, 110, flare=6, arch=11)
    tie(s, [(120, 16), (135, 17), (150, 18), (165, 16), (180, 14)], LIGHT, offset=5)
    mesh(u, 131, 9, 33)
    mesh(u, 145, 7, 48)
    u.panel(ACCENT, [(12, 4, 18), (66, 36, 68), (92, 48, 65), (143, 13, 24)])
    u.cap(SHADE, 246, 30, thread=None)


def crux(s):
    s.sole(9, 2, 0.98, 1, rim=SOLE, style="wedge")
    u = Upper(s, 97, 113, 32, back=9, scoop=13)
    u.roll(ACCENT, 4)
    pull(s, 105, ACCENT, 14, back=7)
    shield(u, SOLE, 211, 59, 2, 19)
    belt(u, 144, 34, ACCENT, bias=16)
    u.counter(SOLE, [(7, 5, 89), (27, 0, 88), (80, 51, 87), (110, 75, 89)])


def corner(s):
    s.sole(11, 2, 0.996, 5, rim=LIGHT, style="wedge")
    u, shaft = boot(s, 288, 4, 8, 0, 35)
    lace(shaft, range(196, 128, -14), range(145, 279, 15), LIGHT, METAL)
    for a in (-95, 95):
        shaft.panel(ACCENT, [(y, a-28+(y-153)/4, a+15+(y-153)/4)
                             for y in shaft.levels[1:]], columns=6)
    u.seam(ACCENT, [(17, 5), (68, 34), (120, 63), (184, 70), (218, 48), (237, 0)], 4)


def surf(s):
    u = trainer(s, 12, 2, -2, 0.99, 114, 109, rim=SOLE, arch=2)
    u.cap(SOLE, 224, 55, thread=None)
    for z in range(86, 165, 19):
        u.panel(ACCENT, [(z, 29, 38), (z+12, 60, 74), (z+17, 62, 70)])
    for z in (138, 158, 178):
        belt(u, z, 9, SHADE, 14)


def baseline(s):
    u = trainer(s, 20, 4, 6, 1.02, 118, 101, rubber=GUM, flare=1)
    bars(s, 6, 12, 19, LIGHT, True)
    vents(s, 198, 4, 7)
    for i in (0, 19):
        u.panel(ACCENT, [(48+i, 60, 84), (83+i, 15, 39), (110+i, 41, 58), (153+i, 72, 87)])
    u.counter(SHADE, [(9, 0, 69), (30, 0, 46), (51, 0, 11)])


def starting_line(s):
    sole(s, 15, 2, 0.99, 8, [(0, 8), (17, 0), (62, 0), (100, 8), (156, 7)], rim=ACCENT)
    studs(s, (165, 193, 221, 240), 7, 6, METAL)
    u = Upper(s, 94, 117, 34, back=5, scoop=6)
    u.roll(ACCENT, 3)
    fins(u, 3, 15, 19, 85)
    tie(s, [(124, 17), (138, 17), (152, 15), (166, 14)], MAIN, offset=-6)
    u.cap(SHADE, 240, 24)


def work_tread(s, thickness, pitch, tip):
    sole(s, thickness, pitch, 1.055, tip, [(0, 11), (12, 6), (72, 6), (90, 14), (133, 14),
                                         (149, 6)], rim=SHADE, belt=ACCENT)
    lugs(s, (22, 43, 64, 154, 175, 196, 217, 238), 17, 6)


def plate(s):
    work_tread(s, 25, 12, 8)
    u, shaft = boot(s, 231, 7, 6)
    lace(shaft, (172, 150, 131), (149, 171, 193, 215))
    u.cap(GOLD, 208, 27, thread=None)
    for a in range(-60, 61, 20):
        rivet(s, lambda h: u.arch(217-27*(a/90)**2, a, h), 3, METAL)
    cuff(shaft, 225, 21, ACCENT, 8)


def galley(s):
    s.open = True
    sole(s, 19, 7, 1.09, 8, [(0, 6), (15, 0), (60, 0), (89, 8), (118, 7), (146, 0)], rim=MAIN)
    front, _ = vamp(s, 91, 137, 0.63, 3, cap=SHADE)
    bind(s, front, ACCENT, 3)
    strap = sling(s, 46, 109, 21, ACCENT)
    buckle(s, strap, 1.53, 0.17, 25, METAL)


def trawler(s):
    work_tread(s, 28, 7, 4)
    u, shaft = boot(s, 342, 11, 15, -3, 46)
    for y in (168, 189, 210):
        cuff(shaft, y, 13, SHADE)
    cuff(shaft, 333, 39, ACCENT)
    buttons(shaft, (314,), 75, 8)
    u.panel(ACCENT, [(20, 59, 88), (67, 25, 90), (125, 44, 87), (183, 79, 87)])


def dial(s):
    work_tread(s, 22, 9, 12)
    u = Upper(s, 112, 121, 46, back=12, scoop=9)
    u.roll(SHADE, 5)
    u.cap(SOLE, 212, 31)
    for z in (134, 151, 168, 185):
        belt(u, z, 7, ACCENT, 7)
    for role, radius, low, high in ((SOLE, 19, 2, 10), (ACCENT, 16, 10, 15), (METAL, 6, 15, 18)):
        s.tube(role, [u.arch(153, 0, low), u.arch(153, 0, high)], radius, 12)


def forest(s):
    work_tread(s, 27, 20, 7)
    u, shaft = boot(s, 260, 8, 13, -2)
    lace(shaft, (189, 166, 143), range(154, 244, 20), ACCENT, GOLD)
    heel_loop(shaft)
    shaft.bolster(SHADE, (184, 1), (197, 8), (220, 8), (230, 1))
    u.cap(SHADE, 229, 51, thread=ACCENT)
    fins(u, 2, 39, 27, 48)


def furnace(s):
    stacked(s, 23, 16, 1.07, 15, SOLE)
    u, shaft = boot(s, 205, 5, -4, 7, 51)
    zip_side(shaft, 74)
    u.cap(METAL, 223, 15, thread=None)
    for z in (139, 165, 191):
        belt(u, z, 24, SHADE, -6, 8)
        for a in (-55, 55):
            rivet(s, lambda h: u.arch(z-6*a/90, a, h), 5, ACCENT, 10)
    broaden(s, 0.38)


CUTS = dict(enumerate((dune, hearth, road, ribbon, leaf, showers, dawn, crux, corner, surf, baseline,
                       starting_line, plate, galley, trawler, dial, forest, furnace), 221))


def build(s, cut):
    CUTS[cut](s)
    if not s.open:
        smooth_upper(s)
