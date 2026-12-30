"""Twenty-four belt blocks. Coordinates follow the rolled waistband in millimetres."""

import numpy as np

from belts.pattern import CLASP, DARK, IVORY, MAIN, SHADE, STEEL, oval, rounded
from belts.waist import LENGTH


def binding(b, height, role, width=2):
    x = np.linspace(-LENGTH / 2, LENGTH / 2, 65)
    b.tape(np.c_[x, np.broadcast_to(height, x.shape), np.full_like(x, 6.35)], width, role, 0.6)


def rail(b):
    b.strap(26)
    b.prong(50, 29, x=-16, radius=2.3)
    for x in (23, 38):
        b.keeper(x, 30, 8, CLASP)
    for x in range(-65, -155, -19):
        b.eyelet(x, 0, 3.2, SHADE)


def bevel(b):
    b.strap(31, shape=lambda x, h: (0, h - 4 * np.exp(-(x/75)**2)))
    with b.rigid():
        plate = np.array([[-36, -12], [23, -12], [36, 12], [-23, 12]])
        b.plate(plate, 11, 8)
        b.inlay(plate*.76, 11.3, DARK)
        b.tape([[-11, -9, 12], [-1, 9, 12]], 3, CLASP)


def pearl(b):
    b.strap(17)
    b.wire(oval(0, 0, 57, 34, 24), 9, 3)
    for x in range(-80, 81, 10):
        b.stud(x, 0, 4.4, IVORY, 11)


def fan(b):
    def flare(x, h):
        return 0, 9 + (h-9) * np.exp(-(x/125)**2)
    b.strap(52, SHADE, shape=flare)
    for side in (-1, 1):
        for i in range(-2, 3):
            b.tape([[x*side, y*i, z] for x, y, z in ((4, 9, 8), (52, 8, 8), (95, 6, 8), (155, 4, 7))],
                   [10, 9, 7, 4], MAIN, 3)
    b.plate(rounded(0, 0, 15, 51, 4), 13, 9)


def lattice(b):
    for y in (-15, 15):
        b.strap(17, y=y)
    for x in range(-150, 151, 50):
        for side in (-1, 1):
            b.tape([[x-18, side*15, 7], [x, 0, 10+side], [x+18, -side*15, 7]], 7, SHADE, 1)
            b.stud(x-18, side*15, 3.5, CLASP, 10)
            b.stud(x+18, side*15, 3.5, CLASP, 10)


def cascade(b):
    b.strap(21)
    b.prong(42, 23)
    for x in (49, 194):
        b.eyelet(x, 0, 8)
    for i, drop in enumerate((26, 40, 54)):
        t = np.linspace(0, 1, 17)
        line = np.c_[49+145*t, -drop*4*t*(1-t), 9+(6+i*3)*np.sin(np.pi*t)]
        b.tube(CLASP, line, 2.4-i*.4)


def mixer(b):
    b.strap(40)
    with b.rigid():
        b.plate(rounded(0, 0, 108, 38, 6), 9, 5, DARK)
        for i, h in enumerate((7, 17, 25, 12, 21, 29, 23, 9, 15, 24, 11)):
            b.plate(rounded(i*9-45, h/2-14, 6, h, 2, 2), 11, 3, CLASP if i%3 else STEEL)


def drop(b):
    b.strap(30)
    b.prong(53, 32, pins=(-6, 6))
    b.keeper(51, 37, 17, DARK)
    b.tape([[51, 8, 11], [54, -13, 16], [68, -43, 21], [74, -79, 24]], 25, MAIN, 2)
    b.tape([[73, -71, 27], [74, -81, 27]], 26, CLASP)


def arrows(b):
    b.strap(39, SHADE)
    for x in range(-180, 181, 30):
        b.tape([[x-10, -15, 7], [x+8, 0, 7], [x-10, 15, 7]], 11, MAIN, 4)
    for x in (-48, 48):
        b.keeper(x, 44, 9, CLASP)


def double_loop(b):
    b.strap(24)
    for x in (-6, 6):
        b.wire(oval(x, 0, 26, 34), 10, 2.5)
    b.tape([[-83, 0, 8], [-40, 0, 10], [-12, 0, 14], [0, 0, 9]], 21, MAIN, 1)
    b.plate(rounded(-61, 0, 11, 31, 4), 15, 12, SHADE)


def daisy(b):
    b.strap(22, shape=lambda x, h: (0, h + 4*np.cos(20*np.pi*x/LENGTH)), count=80)
    for i in range(8):
        t = i*np.pi/4
        b.stud(14*np.cos(t), 14*np.sin(t), 6.8, IVORY, 10)
    b.stud(0, 0, 9, CLASP, 12)
    for x in (-88, -44, 44, 88):
        b.eyelet(x, 0, 6)


def descent(b):
    b.strap(28, shape=lambda x, h: (-15*np.maximum(0, 1-abs(x)/126), h))
    for sign in (-1, 1):
        for h in (-7, 7):
            b.tape([[sign*x, h-15+15*x/126, 7] for x in range(0, 127, 14)], 3, IVORY)
    b.plate(rounded(0, -14, 40, 29, 7), 12, 8)
    b.plate(rounded(0, -14, 23, 16, 5), 13, 4, DARK)


def bib(b):
    b.strap(20)
    binding(b, 0, CLASP, 5)
    for x in (-90, 90):
        b.plate(rounded(x, -10, 23, 51, 6), 10, 6, SHADE)
        b.eyelet(x, -22, 7, STEEL, z=12)
        b.stud(x, 3, 5, CLASP, 12)


def pencils(b):
    b.strap(35)
    b.prong(47, 39)
    with b.rigid(recess=24):
        b.plate(rounded(117, -8, 66, 64, 6), 12, 9, SHADE)
        for i in range(3):
            x, tip = 99+18*i, 40+7*i
            b.tube(CLASP, [(x, -31, 15), (x, tip, 15)], 5, 6)
            b.tube(IVORY, [(x, tip, 15), (x, tip+9, 15)], 2, 6)
        b.plate(rounded(117, -14, 68, 34, 5), 21, 11, MAIN)
        for x in (90, 108, 126, 144):
            b.stud(x, -14, 3, STEEL, 23)


def signal(b):
    b.strap(46)
    for y in (-16, 16):
        binding(b, y, STEEL, 7)
    for side in (-1, 1):
        b.plate(rounded(side*18, 0, 32, 43, 6), 12, 9, DARK)
        b.plate(rounded(side*18, 0, 16, 27, 4), 14, 6, CLASP)
    for y in (-9, 9):
        b.tube(STEEL, [(-10, y, 13), (10, y, 13)], 3)


def measure(b):
    b.strap(29)
    b.keeper(-53, 38)
    b.prong(52, 31)
    with b.rigid(recess=31):
        b.plate(rounded(122, -9, 68, 65, 16), 28, 26, DARK)
        b.plate(oval(124, -7, 51, 51, 24), 31, 8, CLASP)
        b.wire(oval(124, -7, 34, 34), 32, 2, MAIN)
        b.plate(rounded(99, -42, 19, 19, 4), 21, 9, STEEL)


def sun(b):
    b.strap(36)
    b.plate(oval(0, 0, 76, 51, 24), 11, 8)
    b.inlay(oval(0, 0, 66, 41, 24), 11.5, SHADE)
    for a in np.linspace(0, np.pi, 11):
        b.tape([[n*np.cos(a), n*.7*np.sin(a)-5, 12] for n in (10, 29)], [1, 4], CLASP)
    b.stud(0, -5, 10, IVORY, 14)


def piano(b):
    b.strap(30, DARK)
    for i in range(-4, 5):
        b.plate(rounded(i*13, 0, 12, 29, 2, 2), 9, 4, IVORY)
    for i in (-4, -3, -1, 0, 1, 3):
        b.plate(rounded(i*13+6.5, 6, 7, 17, 2, 2), 12, 4, MAIN)
    for x in (-68, 68):
        b.keeper(x, 34, 8, CLASP)


def reef(b):
    b.strap(13, SHADE)
    with b.rigid():
        t = np.linspace(0, 2*np.pi, 49)
        for side in (-1, 1):
            path = np.c_[side*37*(1-np.cos(t))-side*16, 16*np.sin(t), 13+side*5*np.sin(t)]
            b.tube(MAIN, path, 5)
            b.keeper(side*73, 21, 12, CLASP)


def surf(b):
    x = np.linspace(-LENGTH/2, LENGTH/2, 65)
    y = 8*np.sin(8*np.pi*x/LENGTH)
    b.strap(24, shape=lambda arc, h: (8*np.sin(8*np.pi*arc/LENGTH), h), count=64)
    binding(b, y-6, IVORY, 4)
    binding(b, y+5, SHADE, 7)
    b.wire(oval(0, 0, 37, 37), 9, 4)


def scallop(b):
    b.strap(19)
    for i in range(-4, 5):
        a = i*.29
        b.tape([[0, -17, 9], [24*np.sin(a), 24*np.cos(a)-17, 14],
                [43*np.sin(a), 43*np.cos(a)-17, 8]], [2, 8, 12], IVORY if i%2 else CLASP, 3)
    b.stud(0, -14, 7, MAIN, 14)


def eclipse(b):
    b.strap(14)
    b.wire(oval(-13, 0, 60, 60, 32), 10, 3.2)
    b.plate(oval(11, 0, 46, 46, 32), 15, 12, DARK)
    b.stud(20, 7, 6, CLASP, 17)


def kite(b):
    b.strap(47, shape=lambda x, h: (-7*np.exp(-(x/68)**2), 10+13*np.exp(-(x/116)**2)))
    for i in range(-2, 3):
        x, y = 40*i, -6+5*abs(i)
        tip = np.array([[x+19, y], [x, y+21], [x-19, y], [x, y-43+10*abs(i)]])
        b.inlay(tip, 8, CLASP if i%2 else MAIN, 13, faceted=True)


def vertebrae(b):
    b.strap(32, DARK)
    for i in range(-8, 9):
        h = 21-abs(i)
        x = i*21
        b.tape([[x-6, -h, 8], [x+5, 0, 10], [x-6, h, 8]], [8, 15, 8], MAIN, 7)
        b.stud(x+5, 0, 3.5, CLASP, 19)


CUTS = (rail, bevel, pearl, fan, lattice, cascade, mixer, drop, arrows, double_loop, daisy, descent,
        bib, pencils, signal, measure, sun, piano, reef, surf, scallop, eclipse, kite, vertebrae)
