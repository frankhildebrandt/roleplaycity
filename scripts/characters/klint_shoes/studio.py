"""239–256. Vintage lasts, open beach footwear and sculptural heels."""

from math import cos, pi, sin

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.breeze_parts.bands import instep, padded, saddle
from footwear.docklauf_parts.trim import belt
from footwear.elegance_parts.heels import carved
from footwear.elegance_parts.panels import cabochon, sash
from footwear.extra_parts.heels import stack, waisted
from footwear.extra_parts.trim import stripe
from footwear.salon_parts.finish import broaden, smooth_upper, stacked
from footwear.summer_parts.sandals import stays
from footwear.summer_parts.straps import ankle, buckle, sling, stud
from footwear.summer_parts.uppers import bind, toe, vamp
from footwear.track_parts.trim import tie

from .construction import boot, buttons, cuff, trainer, zip_side
from .tailoring import bars, derby, pump, rosette, shield


def saddle_shoe(s):
    u = derby(s, 13, 9, 8, 118)
    u.panel(ACCENT, [(63, 81, 89), (96, 0, 89), (122, 1, 88), (161, 1, 75), (181, 21, 40)])
    bars(s, 4, 12, 17, LIGHT, True)
    u.seam(THREAD, [(89, 39), (110, 63), (139, 66), (167, 47)], lift=3)
    u.cap(MAIN, 214, 17, thread=SHADE)


def beat(s):
    s.sole(9, 39, 0.974, 31, rim=SHADE, style="custom")
    carved(s, (0, 56, 23, 22), (0.85, 44, 27, 31), role=SHADE, power=0.57)
    u, shaft = boot(s, 201, 4, 5, 6, 32)
    zip_side(shaft, -81)
    s.tube(ACCENT, [u.arch(z, 0, 1) for z in range(120, 283, 8)], 2.8)
    shaft.panel(ACCENT, [(141, 46, 61), (171, 66, 104), (199, 98, 125)])


def poppy(s):
    pump(s, 23, 5, 201, 0, 38, SHADE)
    carved(s, (0, 43, 26, 24), (0.75, 43, 23, 26))
    strap = sash(s, 142, 22, -9, ACCENT)
    rosette(s, strap(0.39, 0, 4), 6, 14)
    broaden(s, 0.23)


def market(s):
    s.open = True
    s.sole(24, 21, 1.07, 6, rim=GUM, role=GUM, style="wedge")
    front, _ = vamp(s, 103, 148, 0.55, 3.8, 19, cap=ACCENT)
    bind(s, front, SHADE, 3)
    for t in np.linspace(-0.75, 0.75, 9):
        cabochon(s, toe(s, t, 172 - 38*t*t, 0.55), (t, 1, 0.42), 4)


def silent(s):
    stacked(s, 9, 29, 0.973, 16)
    u, shaft = boot(s, 237, 5, 8, 3, 37)
    shaft.panel(ACCENT, [(134, -52, 23), (161, -64, 39), (205, -76, 57), (234, -92, 63)], 13)
    for i in range(5):
        buttons(shaft, [154 + 17*i], 24 + 6*i, 5, GOLD)
    u.cap(SHADE, 223, 17, thread=ACCENT)


def terrace(s):
    u = trainer(s, 15, 6, 14, 1, 118, 94, rim=GUM, rubber=GUM)
    tie(s, [(126, 16), (138, 16), (150, 14), (162, 14), (174, 13)], LIGHT)
    u.panel(ACCENT, [(20, 54, 72), (80, 28, 62), (127, 52, 68), (190, 41, 52)])
    for z in (136, 152):
        belt(u, z, 15, MAIN, thickness=12)
    shield(u, SHADE, 228, 21, 2, -13)


def canvas(s):
    s.open = True
    s.sole(21, 13, 1.02, 2, rim=GUM, style="wedge")
    front, _ = vamp(s, 119, 161, 0.7, 2.8, -24)
    bind(s, front, ACCENT, 3)
    sling(s, 52, 143, 23, MAIN)
    for side in (-1, 1):
        for d in (5, 10, 15):
            stripe(s, side, ACCENT, d, 2.4)


def braid(s):
    s.open = True
    s.sole(13, 8, 1.025, rim=SHADE, style="wedge")
    for i, role in enumerate((MAIN, ACCENT, MAIN)):
        def rope(t, d, h):
            a = 3*pi*t + i*2*pi/3
            return instep(s, t, 181 + 16*sin(a) + d, 1+h+(6+6*cos(a))*(1-t*t))
        padded(s, role, rope, np.linspace(-1, 1, 55), 14, 7)
    sling(s, 59, 135, 14, ACCENT)


def pool(s):
    s.open = True
    s.sole(30, 3, 1.09, 7, rim=MAIN, style="wedge")
    for i in range(5):
        def rib(t, d, h):
            return instep(s, t, 145 + 15*i + 10*cos(pi*t) + d, 1+h)
        padded(s, ACCENT if i in (0, 4) else MAIN, rib, np.linspace(-1, 1, 23), 15, 11)


def hibiscus(s):
    s.open = True
    s.sole(14, 26, 1.025, rim=GUM, style="wedge")
    strap = saddle(s, 180, 34, -13)
    rosette(s, strap(0.16, 0, 5), 10, 25, GOLD)
    sling(s, 57, 123, 19, ACCENT)


def regatta(s):
    s.open = True
    s.sole(19, 9, 1.04, 4, rim=LIGHT, style="wedge")
    for z, bias in ((138, -7), (192, 16)):
        strap = saddle(s, z, 30, bias)
        buckle(s, strap, 0.5, 0.12, 33, METAL)
        s.tube(ACCENT, [strap(t, 0, 5) for t in np.linspace(-0.94, 0.35, 18)], 3)
    tail = sling(s, 62, 115, 18, ACCENT)
    stud(s, tail, 1.38, METAL, 6)


def shells(s):
    s.open = True
    s.sole(11, 12, 1.02, rim=SHADE, style="block")
    cuff_band = ankle(s, 148, 17, ACCENT)
    stays(s, 148, 53, 14)
    buckle(s, cuff_band, 1.37, 0.23, 22)
    for z in (159, 191):
        def flute(t, d, h):
            return instep(s, t, z + d + 7*cos(4*pi*t), 1+h)
        padded(s, MAIN, flute, np.linspace(-1, 1, 41), 25, 4)
        s.tube(ACCENT, [flute(t, 11, 4) for t in np.linspace(-1, 1, 41)], 2)


def wave(s):
    pump(s, 85, 25, 185, -53, 40, SHADE)
    carved(s, (0, 49, 16, 10), (0.23, 24, 12, 9), (0.49, 46, 11, 9),
           (0.71, 66, 14, 11), (0.93, 37, 24, 21), role=ACCENT, power=0.46)
    for t in (-0.3, 0, 0.3):
        cabochon(s, toe(s, t, 215 + 34*t, 0.74), (t, 1, 0.4), 8)


def spire(s):
    s.sole(23, 34, 1.01, 38, rim=SHADE, style="block")
    u, shaft = boot(s, 249, 4, 24, 12, 37)
    for a in range(-150, 181, 60):
        shaft.panel(ACCENT, [(155, a-4, a+4), (186, a-21, a+21), (241, a-2, a+2)], 6)
    shield(u, ACCENT, 229, 44, 2, -13)


def wings(s):
    pump(s, 64, 9, 183, 37, 15, ACCENT, 23)
    waisted(s, 20, 11, ACCENT, 0.24)
    for side in (-1, 1):
        for i in range(3):
            root = toe(s, side*0.49, 188 + i*15, 0.74)
            peak = root + [side*(17 + 6*i), 49 - 12*i, -53]
            s.loft(ACCENT if i == 1 else MAIN,
                   [[p + [side*x, y, z] for x, y, z in ((0, 0, -w), (4, 2, -w), (4, 2, w), (0, 0, w))]
                    for p, w in ((root - [side*5, 3, 0], 6), ((root+peak)/2, 13), (peak, 1))])


def helix(s):
    s.sole(17, 26, 1.01, 22, rim=ACCENT, style="block")
    u, shaft = boot(s, 317, 6, 7, 4)
    for offset in (0, 180):
        shaft.panel(ACCENT, [(y, a-18, a+18) for y, a in
                             zip(np.linspace(149, 310, 39), np.linspace(offset, offset+540, 39))], 5, 4)
    u.cap(ACCENT, 247, 66, thread=GOLD)


def orbit(s):
    pump(s, 72, 17, 204, 0, 8, thickness=12)
    stack(s, SOLE, (0, 21, 21), (5, 22, 22))
    for i in range(4):
        y = 5 + 17*i
        r = 21 - 3*sin(pi*i/3)
        stack(s, ACCENT if i%2 else MAIN, (y, r-6, r-6), (y+8, r+4, r+4), (y+17, r-6, r-6))
    strap = sash(s, 138, 22, 17, ACCENT)
    cabochon(s, strap(0, 0, 4), (0, 1, 0.6), 13)


def cloud(s):
    s.sole(36, 8, 1.075, 7, rim=ACCENT, style="wedge")
    u, shaft = boot(s, 282, 14, 5, -4, 53)
    for y in range(181, 279, 31):
        cuff(shaft, y, 31, MAIN, 13)
    for z in (146, 174, 202):
        belt(u, z, 26, MAIN, 7, 12)
    u.cap(ACCENT, 236, 19)
    broaden(s, 0.35)


CUTS = dict(enumerate((saddle_shoe, beat, poppy, market, silent, terrace, canvas, braid, pool,
                       hibiscus, regatta, shells, wave, spire, wings, helix, orbit, cloud), 239))


def build(s, cut):
    CUTS[cut](s)
    if not s.open:
        smooth_upper(s)
