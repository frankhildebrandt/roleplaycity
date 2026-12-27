"""Two parking rows and a one-way loop, viewed from the street towards -Z."""

from math import pi

from examples.baudi.hof.belag import Deck, slab
from examples.baudi.hof.druck import CREAM, DARK, GOLD, PETROL, TEAL


def wheelchair(p, x, z):
    def point(u, v):
        return p.point(x+u, z+v)

    p.d.arc((point(-.85, -.2), point(.36, 1.01)), 14, 248, fill=CREAM, width=round(.18*p.scale))
    p.d.ellipse((point(-.59, -.98), point(-.15, -.54)), fill=CREAM)
    p.line(CREAM, .18, (x-.36, z-.47), (x-.25, z+.15), (x+.43, z+.15),
           (x+.72, z+.77), (x+.98, z+.68))
    p.line(CREAM, .16, (x-.29, z-.16), (x+.28, z-.16))


def family(p, x, z):
    for u, size in ((x-.38, 1), (x+.47, .69)):
        base = z+.82
        r = size*.21
        head = base-1.6*size
        p.d.ellipse((p.point(u-r, head-r), p.point(u+r, head+r)), fill=CREAM)
        p.line(CREAM, .3*size, (u, head+.29*size), (u, base-.64*size))
        p.line(CREAM, .18*size, (u-.22*size, base), (u, base-.77*size), (u+.22*size, base))
        p.line(CREAM, .15*size, (u-.48*size, base-.76*size), (u, base-1.22*size),
               (u+.48*size, base-.76*size))


def bays(p, side, near):
    z0, z1 = (4, 9.5) if near else (16.5, 22)
    mid = (z0+z1)/2
    front = z1-.18 if near else z0+.18
    stop = z0+.54 if near else z1-.54
    left, right = sorted((side*3.4, side*7))
    p.rect("#277998" if near else PETROL, left, z0, right, z1)
    (wheelchair if near else family)(p, side*5.61, mid)
    for i in range(10):
        z = z0+.53*i
        p.line(CREAM, .095, (side*3.42, z), (side*4.29, z+.55))
    p.line(CREAM, .09, (side*4.32, z0), (side*4.32, z1))
    p.line(CREAM, .12, (side*3.39, z0), (side*3.39, z1))
    for i in range(6):
        x = side*(7+i*2.75)
        p.line(CREAM, .115, (x, z0), (x, z1))
        p.line(CREAM, .115, (x-.24, front), (x+.24, front))
        mid_x = side*(5.6 if not i else 5.625+i*2.75)
        idx = (7+i if side > 0 else 6-i) + (0 if near else 12)
        p.label(mid_x, front+(-.27 if near else .27), f"{idx:02d}", .57, CREAM, .79)
        p.line(GOLD, .14, (mid_x-.68, stop), (mid_x+.68, stop))


def promenade(p):
    for z0, z1 in ((4, 9.5), (16.5, 22)):
        p.paving(-3.4, z0, 3.4, z1)
    p.rect(DARK, -2.72, 9.5, 2.72, 16.5)
    for i in range(8):
        z = 10.13 + i*.82
        p.rect(CREAM, -2.44, z-.22, 2.44, z+.22)
    for z in (9.21, 16.79):
        for i in range(-2, 3):
            p.line(GOLD, .06, (-2.63, z+.08*i), (2.63, z+.08*i))
    for s in (-1, 1):
        p.line(GOLD, .15, (s*2.74, 3.84), (s*2.74, 22.42))
        p.line(TEAL, .21, (s*2.95, 4), (s*2.95, 9.5))
        p.line(TEAL, .21, (s*2.95, 16.5), (s*2.95, 22))
        p.line(GOLD, .15, (s*2.74, 3.84), (s*27.8, 3.84))
    for z in (1.85, 6.35, 19.35, 26.45):
        for i in range(2):
            y = z+i*.52
            p.line(PETROL, .22, (-.79, y+.28), (0, y-.24), (.79, y+.28))
    p.rect(PETROL, -2.18, 27.82, 2.18, 29.27, .16)
    p.label(0, 28.54, "EINGANG", 1.05, CREAM, 3.86)


def asphalt():
    p = Deck(-28, 0, 56, 31, 36)
    p.paving(-28, 0, 28, 4)
    p.paving(-20.75, 22, 20.75, 31)
    for side in (-1, 1):
        for near in (True, False):
            bays(p, side, near)
        p.line(CREAM, .12, (side*27.71, 4.3), (side*27.71, 30.9))
        p.arrow(side*12.91, 13, -pi/2, 1.32)
        if side > 0:
            p.line(CREAM, .43, (24.22, 15.62), (24.22, 13.66), (23.55, 13), (22.81, 13))
            p.d.polygon([p.point(x, z) for x, z in ((21.63, 13), (23.06, 12.21), (23.06, 13.79))], fill=CREAM)
        else:
            p.line(CREAM, .43, (-21.74, 13), (-23.56, 13), (-24.22, 13.66), (-24.22, 14.55))
            p.d.polygon([p.point(x, z) for x, z in ((-24.22, 15.86), (-25.02, 14.39), (-23.42, 14.39))], fill=CREAM)
        for z in (19.87, 27.35):
            p.arrow(side*24.22, z, 0 if side > 0 else pi, 1.18)
        for k in range(7):
            x = side*(20.87 + k*.93)
            p.line(GOLD, .14, (x, 4.15), (x+side*.76, 8.86))
    promenade(p)
    return p.finish()


def parkplatz(m):
    slab(m, asphalt, 56, 31, [(s*21.35, z) for s in (-1, 1) for z in (-5.85, 1.1, 7.5)])
