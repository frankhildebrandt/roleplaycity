"""207–220. Dancefloor boots, platforms and board shoes."""

import numpy as np

from footwear import ACCENT, GOLD, GUM, LIGHT, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.docklauf_parts.trim import belt, zipper
from footwear.elegance_parts.heels import carved, oval
from footwear.salon_parts.finish import broaden, smooth_upper
from footwear.track_parts.soles import sole
from footwear.track_parts.trim import pull, tie, vents

from .construction import boot, buttons, cuff, fins, trainer, zip_side
from .tailoring import monk, pump, shield


def arc(s):
    s.sole(16, 45, 1.03, 14, rim=ACCENT, style="custom")
    oval(s)
    u, shaft = boot(s, 231, 6, 12, 4)
    zip_side(shaft, 63, 55)
    u.panel(ACCENT, [(14, 17, 89), (40, 26, 82), (83, 53, 77), (161, 68, 84), (215, 72, 81)])
    u.cap(SHADE, 227, 28)


def pulse(s):
    pump(s, 72, 24, 177, 24, 30, ACCENT, 19)
    carved(s, (0, 55, 17, 16), (0.32, 43, 7, 9), (0.7, 32, 20, 12),
           (0.88, 39, 20, 26), role=ACCENT, power=0.38)
    for t in (0.25, 0.5, 0.75):
        z = 55 - 26*t
        s.tube(GOLD, [(-15, 72*t, z), (15, 72*t, z)], 3, 8)


def blackout(s):
    s.sole(18, 26, 1, 34, rim=SHADE, style="block")
    u, shaft = boot(s, 273, 4, -12, 6, 36)
    monk(u, 156, 23, 18, METAL)
    for y in (190, 245):
        cuff(shaft, y, 22)
        buttons(shaft, (y - 11,), 65, 7)
    u.cap(METAL, 259, 47, thread=None)


def mirror(s):
    s.sole(12, 46, 1, 6, rim=SHADE, style="custom")
    carved(s, (0, 36, 24, 22), (0.55, 48, 16, 14), (0.94, 44, 26, 28), role=METAL)
    u, shaft = boot(s, 219, 5, 9, -6)
    for a in range(-150, 181, 30):
        shaft.panel(ACCENT, [(154, a-1, a+1), (183, a-13, a+13), (213, a-1, a+1)])
    shield(u, ACCENT, 226, 31, 5, 7)


def corset(s):
    s.sole(19, 32, 1.01, 21, rim=SHADE, style="block")
    u, shaft = boot(s, 338, 6, 7, -3)
    lace(shaft, (181, 161, 141), range(157, 329, 22), ACCENT, GOLD)
    for sign in (-1, 1):
        shaft.panel(ACCENT, [(y, sign*74-9, sign*74+9) for y in shaft.levels[1:]], lift=3)
    u.cap(SHADE, 218, 26, thread=GOLD)


def saw(s):
    teeth = [(0, 10), (15, 0)]
    for z in range(32, 218, 28):
        teeth.extend(((z, 0), (z+7, 14), (z+10, 0)))
    sole(s, 43, 11, 1.08, 12, teeth, rim=SHADE, belt=ACCENT, flare=3)
    u, shaft = boot(s, 215, 9, 0, 15, 48)
    cuff(shaft, 205, 35, ACCENT, 7)
    buttons(shaft, (186,), 0, 10)
    u.cap(ACCENT, 223, 51)
    broaden(s, 0.3)


def strobe(s):
    s.sole(35, 18, 1.035, 8, rim=ACCENT, style="wedge")
    u, shaft = boot(s, 260, 7, -9, -3)
    zip_side(shaft, 0)
    for y in range(164, 251, 20):
        cuff(shaft, y, 10, LIGHT if y % 40 == 4 else ACCENT, 3)
    for z in (138, 168, 198):
        belt(u, z, 13, ACCENT, -14)


def scrap(s):
    u = trainer(s, 16, 2, 1, 1.01, 112, 95, rubber=GUM)
    tie(s, [(119, 20), (137, 19), (155, 18), (173, 17)], LIGHT)
    u.panel(ACCENT, [(36, 24, 56), (67, 13, 69), (109, 35, 84), (137, 33, 45)])
    for z in range(52, 121, 10):
        u.seam(THREAD, [(z, 42), (z+6, 54)], lift=3.6)
    u.cap(SHADE, 210, 8, thread=LIGHT)


def pillow(s):
    u = trainer(s, 31, 4, 9, 1.11, 114, 118, flare=5, rim=GUM)
    u.counter(ACCENT, [(9, 12, 88), (40, 1, 89), (64, 21, 86), (83, 53, 84)], 5)
    for z in (135, 162, 189):
        belt(u, z, 18, LIGHT, thickness=8)
    vents(s, 209, 4, 6, 3)
    broaden(s, 0.32)


def viaduct(s):
    u = trainer(s, 34, 10, 7, 1.045, 117, 116, flare=8, arch=17)
    fins(u, 4, 32, 28, 61)
    tie(s, [(125, 19), (141, 20), (157, 18), (173, 16)], ACCENT, radius=3)
    pull(s, 124, ACCENT, 22, back=7)
    u.cap(SHADE, 240, 33)


def vert(s):
    s.sole(24, 3, 1.07, 3, role=GUM, rim=LIGHT, style="wedge")
    u, shaft = boot(s, 188, 11, 6, 2, 46)
    lace(shaft, (193, 176, 159, 142), (143, 159, 175), LIGHT)
    shaft.bolster(ACCENT, (145, 0), (151, 6), (176, 8), (183, 0))
    u.panel(ACCENT, [(58, 73, 89), (105, 35, 90), (135, 34, 87), (177, 53, 82)], lift=5, sides=(1,))


def sling(s):
    u = trainer(s, 26, 6, 10, 1.045, 119, 109, rim=SHADE)
    u.cap(SHADE, 231, 36)
    u.seam(ACCENT, [(13, 2), (54, 36), (116, 77), (178, 69)], 3.5)
    for z, bias in ((145, -27), (178, 26)):
        monk(u, z, 20, bias, METAL)


def diagonal(s):
    u = trainer(s, 19, 1, 6, 1.01, 121, 99, rubber=GUM, arch=1)
    u.panel(SHADE, [(22, 10, 88), (57, 12, 79), (126, 54, 89), (164, 80, 88)])
    zipper(s, lambda z, d, h: u.arch(z, (z-167)*0.46 + d, h), np.linspace(135, 207, 12))
    broaden(s, -0.18)


def checker(s):
    u = trainer(s, 38, 2, 14, 1.055, 124, 112, rim=SOLE)
    for row in range(3):
        for i in range(row % 2, 9, 2):
            z, a = 38 + 16*i, 28 + row*18
            u.panel(ACCENT, [(z, a, a+17), (z+15, a, a+17)])
    tie(s, [(136, 18), (155, 17), (174, 15)], MAIN, radius=3.5)
    u.cap(ACCENT, 235, 16)


CUTS = dict(enumerate((arc, pulse, blackout, mirror, corset, saw, strobe,
                       scrap, pillow, viaduct, vert, sling, diagonal, checker), 207))


def build(s, cut):
    CUTS[cut](s)
    smooth_upper(s)
