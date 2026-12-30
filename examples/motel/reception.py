"""Public desk, wall-mounted key cabinet, counter accessories and pendant."""

from math import cos, sin

import greenware as gw
from PIL import Image, ImageDraw

import art
import finishes
import paint
from palette import (BRASS, BRONZE, CEDAR, CORAL, GOLD, HONEY, INK, LIT, NAVY, OAK, PETROL,
                     RUST, SHELL, WALNUT, WHITE)
from signs import badge
from turning import turned


def desk(m):
    """Fluted counter with an open staff side and worktop at exactly 1.08 m."""
    m.box(NAVY, (0, 0, .086), (3.194, .738, .172), .022)
    m.box(PETROL, (0, -.301, .578), (3.198, .146, .917))
    m.box(WALNUT, (0, -.023, 1.008), (3.37, .88, .082), .018)
    m.box(HONEY, (0, -.023, 1.046), (3.448, .914, .068), .018)
    m.box(GOLD, (0, -.461, 1.012), (3.377, .012, .021), last=1)
    for x in (-1.542, 1.542):
        m.box(OAK, (x, .024, .572), (.12, .701, .884), .011)
        m.box(BRASS, (x, -.389, .554), (.066, .059, .828), last=1)
    for i in range(-19, 20):
        if abs(i) > 5:
            m.box(HONEY if i%2 else OAK, (i*.077, -.392, .574), (.066, .052, .776), .009, 0)
    for z in (.176, .943):
        m.box(CEDAR, (0, -.392, z), (3.192, .077, .081), last=1)
        m.box(BRASS, (0, -.437, z), (3.193, .018, .022), last=1)
    m.disk(BRASS, (0, -.401, .563), .362, .088, "y", 32, 1)
    badge(m, 0, -.449, .563, .33)
    for x in (-.838, .838):
        m.box(OAK, (x, .034, .531), (1.384, .559, .041), last=1)
    m.box(CEDAR, (0, .051, .558), (.097, .589, .849), last=1)
    m.solid("empfang", (0, -.018, .54), (3.41, .889, 1.08))


def keys(m):
    """Two rows per storey, in the same left-to-right order as the courtyard."""
    m.box(WALNUT, (0, 0, 0), (2.286, .094, 1.559), .025)
    board = gw.box(2.16, .03, 1.44, at=(0, -.048, 0))
    paint.faces(m, board, PETROL, art.labels)
    for s in (-1, 1):
        m.box(finishes.JOINERY, (s*1.133, -.069, 0), (.088, .128, 1.564), .013, 1)
        m.box(finishes.BIRCH, (0, -.069, s*.758), (2.4, .168, .083), .015, 1)
        m.box(BRASS, (0, -.162, s*.758), (2.318, .019, .021), last=0)
    m.box(BRASS, (0, -.078, 0), (2.18, .023, .013), last=1)
    for n in range(20):
        x, z = (n%5-2)*.432, .579-(n//5)*.36
        m.disk(BRASS, (x, -.105, z), .017, .091, "y", 8, 1)
        m.disk(GOLD, (x, -.156, z), .024, .032, "y", 12, 0)


def key(m):
    """Hang from the hook centre. The brass key and enamel fob share a split ring."""
    m.lathe(BRASS, (0, 0, -.022), [(.051, 0), (.051, .014), (.04, .014), (.04, 0)],
            16, 1, axis="-y")
    m.oval(CORAL, (-.033, .008, -.14), (.048, .024, .089), 1, (0, 14, 0), 10)
    m.disk(GOLD, (-.032, -.017, -.132), .015, .009, "y", 8, 0)
    m.box(GOLD, (.034, .003, -.13), (.022, .021, .152), last=1, turn=(0, -13, 0))
    for z in (-.162, -.191):
        m.box(BRASS, (.064, .003, z), (.044, .017, .018), last=0, turn=(0, -13, 0))
    m.box(CORAL, (-.024, 0, -.119), (.072, .035, .194), first=2)


def bell(m):
    turned(m, INK, [(.091, 0), (.095, .004), (.095, .017), (.084, .027), (.075, .033)],
           (0, 2, 4), (0, 4))
    m.disk(BRASS, (0, 0, .018), .0955, .006, sides=32, last=0)
    turned(m, finishes.spun_brass, [(.083, .032), (.086, .036), (.086, .039), (.082, .043),
           (.074, .046), (.07, .06), (.064, .074), (.055, .085), (.043, .094),
           (.03, .101), (.015, .104)], (0, 2, 4, 6, 8, 10), (0, 6, 10))
    m.disk(INK, (0, 0, .106), .01, .032, sides=12, last=1)
    m.disk(GOLD, (0, 0, .124), .023, .01, sides=20, last=1)


def guest_pages():
    image = Image.new("RGB", (432, 300), WHITE)
    d = ImageDraw.Draw(image)
    for x in (4, 225):
        art.lettering(d, (x+100, 34), "Gästebuch", 26, PETROL, "name")
        for i in range(7):
            y = 62 + i*31
            d.line((x+10, y, x+193, y), fill=HONEY, width=2)
            if x == 4 or i < 2:
                path = [(x+19+j, y+17+sin(j*.32+i*3)*4+cos(j*.72)*3) for j in range(93+i*4)]
                d.line(path, fill=NAVY, width=2)
    return image


def book(m):
    m.box(RUST, (0, 0, .012), (.474, .333, .024), .008)
    for s in (-1, 1):
        m.box(SHELL, (s*.111, 0, .032), (.22, .305, .032), .007)
    m.print(guest_pages, (0, 0, .049), .44, .298, (-90, 0, 0), 1)
    m.box(BRASS, (0, 0, .049), (.007, .315, .005), last=1)
    for z in (.027, .035, .043):
        for x in (-.111, .111):
            m.box(HONEY, (x, -.153, z), (.201, .002, .001), last=0)
    m.tube(INK, [(.11, -.131, .056), (.181, .021, .056)], .006, 0, sides=12)
    m.tube(BRASS, [(.11, -.131, .056), (.105, -.142, .056)], .004, 0)
    m.tube(GOLD, [(.168, -.01, .062), (.181, .018, .062)], .002, 0)
    m.tube(GOLD, [(.157, -.03, .056), (.165, -.013, .056)], .007, 0)


def pendant(m):
    """Anchor on the ceiling, with the centre of the glowing globe 0.53 m below."""
    m.disk(BRONZE, (0, 0, -.023), .086, .046, sides=28, last=1)
    m.disk(INK, (0, 0, -.207), .013, .366, sides=12, last=1)
    m.put(INK, gw.cylinder(.013, .39, at=(0, 0, -.39), sides=24), first=2)
    for level, rings in enumerate((12, 8, 6)):
        globe = gw.ellipsoid(.198, .198, .196, at=(0, 0, -.53), segments=28, rings=rings)
        m.put(LIT, globe, first=level, last=level)
    turned(m, finishes.ENAMEL, [(.25, -.473), (.248, -.453), (.24, -.432), (.211, -.389),
           (.17, -.354), (.123, -.333), (.077, -.321), (.06, -.31), (.049, -.29)],
           (0, 2, 4, 6, 8), (0, 4, 8), sides=36)
    m.disk(GOLD, (0, 0, -.472), .251, .018, sides=36, last=0)
    m.disk(BRASS, (0, 0, -.296), .054, .068, sides=20, last=0)
